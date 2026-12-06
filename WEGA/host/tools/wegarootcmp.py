#!/usr/bin/env python3
"""Compare the WEGA 3.1 and ZEUS 3.21 root trees and write a Markdown report.

Usage: wegarootcmp.py [WEGA_ROOT [ZEUS_ROOT [REPORT.md]]]

Files are compared by their contents; file modes and timestamps are ignored.
Copyright suffixes in SCCS ids and crt0 build stamps are normalized only when
checking for differences limited to those strings. A higher ZEUS SCCS revision
takes precedence over the other content-based categories.
"""
import argparse
import collections
import importlib.util
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, '..', '..'))
P8000 = os.path.dirname(REPO)

_COVERAGE_SPEC = importlib.util.spec_from_file_location(
    'wega_coverage', os.path.join(HERE, 'coverage.py')
)
_COVERAGE = importlib.util.module_from_spec(_COVERAGE_SPEC)
_COVERAGE_SPEC.loader.exec_module(_COVERAGE)

CATEGORIES = {
    'identical': 'Byte-identical',
    'strings': 'Differences limited to copyright/crt0 strings',
    'content': 'Additional content differences',
    'newer': 'Newer SCCS revision in ZEUS',
    'unreadable': 'Unreadable',
}
ONLY_WEGA = 'Present only in WEGA'
ONLY_ZEUS = 'Present only in ZEUS'

SCCS_RECORD = re.compile(rb'@\[\$\][^\x00\r\n]*')
PRINTABLE_STRING = re.compile(rb'[\x20-\x7e]{4,}')
CRT0_STAMP = re.compile(
    rb'(\bRev\s*:\s*)\S+(\s+)\d\d/\d\d/\d\d \d\d:\d\d:\d\d'
)
COPYRIGHT = re.compile(
    rb'(?i)(?:'
    rb'\.{2,}\s*1981\s+87wega3\.2c?\.?'
    rb'|copr\.?\s*1981\s+(?:87wega3\.2c?|zilog(?:\s*,?\s*inc\.?)?)\.?'
    rb'|zilog\s*,?\s*inc\.?'
    rb'|87wega3\.2c?'
    rb'|x{9}\s*\(c\)\s*1982\s*x{20,}'
    rb'|copyright\s*\(c\)\s*1982\s+relational database systems,\s*inc\.?'
    rb')'
)
REVISION = re.compile(rb'(?<![\w.])(\d+(?:\.\d+)+)(?![\w.])')
CRT0_REVISION = re.compile(rb'\bRev\s*:\s*(\d+(?:\.\d+)+)')
SCCS_ID = re.compile(rb'^@\[\$\]([^\t ]+)')


def files_below(root):
    """Return files below root, excluding its top-level tmp directory."""
    result = set()
    for directory, subdirs, filenames in os.walk(root):
        if os.path.abspath(directory) == os.path.abspath(root):
            subdirs[:] = [name for name in subdirs if name != 'tmp']
        subdirs.sort()
        filenames.sort()
        for name in filenames:
            result.add(os.path.relpath(os.path.join(directory, name), root))
    return result


def sccs_revisions(data):
    """Map SCCS id names to their recorded numeric revisions."""
    found = {}
    for record in SCCS_RECORD.findall(data):
        name_match = SCCS_ID.match(record)
        if not name_match:
            continue
        name = name_match.group(1).decode('latin-1')
        if name in ('crt0.s', 'scrt0.s'):
            match = CRT0_REVISION.search(record)
        else:
            match = REVISION.search(record, name_match.end())
        if match:
            found.setdefault(name, set()).add(revision_tuple(match.group(1)))
    return found


def revision_tuple(value):
    return tuple(int(part) for part in value.decode('ascii').split('.'))


def newer_zeus_revisions(wega_data, zeus_data):
    wega = sccs_revisions(wega_data)
    zeus = sccs_revisions(zeus_data)
    common = wega.keys() & zeus.keys()
    ordered_names = []
    for record in SCCS_RECORD.findall(zeus_data):
        name_match = SCCS_ID.match(record)
        if not name_match:
            continue
        name = name_match.group(1).decode('latin-1')
        if name in common and name not in ordered_names:
            ordered_names.append(name)

    ordered_names = (
        [name for name in ordered_names if name in ('crt0.s', 'scrt0.s')]
        + [name for name in ordered_names if name not in ('crt0.s', 'scrt0.s')]
    )
    return [
        (name, max(wega[name]), max(zeus[name]))
        for name in ordered_names
        if max(zeus[name]) > max(wega[name])
    ]


def normalize_string(value):
    if value.startswith(b'@[$]') and (b'crt0.s' in value or b'scrt0.s' in value):
        value = CRT0_STAMP.sub(rb'\1<REV>\2<DATE>', value)
    value = re.sub(
        rb'(?i)(plzasm\s+[\d.]+\s+\d+\s+)'
        rb'(?:\.{8,}|copyright\s+by\s+'
        rb'(?:87wega3\.2c?\s*\.?|zilog\s*,\s*inc\.?))'
        rb'(?=\s+\d{4},)',
        rb'\1<COPYRIGHT>',
        value,
    )
    value = re.sub(
        rb'(?<=-)[ \t]{2,},\s*inc\.?', b' <COPYRIGHT>', value, flags=re.IGNORECASE
    )
    value = COPYRIGHT.sub(b'<COPYRIGHT>', value)
    return re.sub(rb'<COPYRIGHT>\s*\.', b'<COPYRIGHT>', value)


def normalize(data):
    if b'\x00' in data:
        return tuple(normalize_string(part) for part in data.split(b'\x00'))
    return normalize_string(data)


def changed_printable_strings(wega_data, zeus_data, limit=3):
    """Summarize non-copyright printable strings that differ between two files."""
    def strings(data):
        return collections.Counter(
            normalize_string(match.group()).decode('latin-1')
            for match in PRINTABLE_STRING.finditer(data)
        )

    wega_only = sorted((strings(wega_data) - strings(zeus_data)).elements())
    zeus_only = sorted((strings(zeus_data) - strings(wega_data)).elements())

    def sample(values):
        shown = [inline_code(value[:100]) for value in values[:limit]]
        if len(values) > limit:
            shown.append('and %d more' % (len(values) - limit))
        return ', '.join(shown)

    details = []
    if wega_only:
        details.append('**WEGA-only strings:** ' + sample(wega_only))
    if zeus_only:
        details.append('**ZEUS-only strings:** ' + sample(zeus_only))
    return '; '.join(details)


def read_file(root, relative):
    try:
        with open(os.path.join(root, relative), 'rb') as source:
            return source.read(), None
    except OSError as error:
        return None, str(error)


def classify(relative, wega_root, zeus_root, in_wega, in_zeus):
    if not in_wega or not in_zeus:
        return 'only', None

    wega_data, wega_error = read_file(wega_root, relative)
    zeus_data, zeus_error = read_file(zeus_root, relative)
    if wega_error or zeus_error:
        return 'unreadable', (wega_error, zeus_error)
    if wega_data == zeus_data:
        return 'identical', (wega_data, zeus_data)

    newer = newer_zeus_revisions(wega_data, zeus_data)
    if newer:
        return 'newer', (wega_data, zeus_data, newer)
    if normalize(wega_data) == normalize(zeus_data):
        return 'strings', (wega_data, zeus_data)
    return 'content', (wega_data, zeus_data)


def format_revision(revision):
    return '.'.join(map(str, revision))


def md_cell(value):
    return str(value).replace('|', r'\|').replace('\n', ' ')


def inline_code(value):
    fence = '`' * (max((len(run) for run in re.findall(r'`+', value)), default=0) + 1)
    padding = ' ' if value.startswith('`') or value.endswith('`') else ''
    return fence + padding + value + padding + fence


def build_report(wega_root, zeus_root, output):
    if not os.path.isdir(wega_root):
        raise ValueError('WEGA directory not found: %s' % wega_root)
    if not os.path.isdir(zeus_root):
        raise ValueError('ZEUS directory not found: %s' % zeus_root)

    wega_files = files_below(wega_root)
    zeus_files = files_below(zeus_root)
    counts = {category: 0 for category in CATEGORIES if category != 'content'}
    counts.update({'only_wega': 0, 'only_zeus': 0})
    rows = {category: [] for category in counts}
    rows.update({'only_wega': [], 'only_zeus': []})
    content_by_kind = {}
    size_by_kind = {}
    _COVERAGE.WEGA = wega_root

    for relative in sorted(wega_files | zeus_files):
        category, data = classify(
            relative, wega_root, zeus_root,
            relative in wega_files, relative in zeus_files
        )
        if category == 'only':
            side = 'only_wega' if relative in wega_files else 'only_zeus'
            counts[side] += 1
            rows[side].append((relative, 'Present only in %s' % side.split('_')[1].upper()))
            continue
        if category == 'content':
            kind = _COVERAGE.kind(relative)
            if len(data[0]) != len(data[1]):
                size_by_kind.setdefault(kind, []).append((
                    relative,
                    'WEGA %d bytes; ZEUS %d bytes' % (len(data[0]), len(data[1]))
                ))
            else:
                string_details = changed_printable_strings(data[0], data[1])
                detail = string_details or 'Contents differ; no differing printable strings found'
                content_by_kind.setdefault(kind, []).append((relative, detail))
            continue
        counts[category] += 1
        if category == 'unreadable':
            left_error, right_error = data
            detail = 'WEGA: %s; ZEUS: %s' % (
                left_error or 'readable', right_error or 'readable'
            )
        elif category == 'newer':
            detail = data[2]
        elif category == 'strings':
            detail = 'WEGA %d bytes; ZEUS %d bytes' % (len(data[0]), len(data[1]))
        else:
            detail = 'Present in both trees with identical contents'
        rows[category].append((relative, detail))

    category_titles = [
        ('only_wega', ONLY_WEGA),
        ('only_zeus', ONLY_ZEUS),
    ]
    for category, title in CATEGORIES.items():
        if category == 'content':
            category_titles.extend(
                ('size:' + kind, 'Different file sizes (%s)' % kind)
                for kind in sorted(size_by_kind)
            )
            category_titles.extend(
                ('content:' + kind, '%s (same size, %s)' % (title, kind))
                for kind in sorted(content_by_kind)
            )
        else:
            category_titles.append((category, title))

    lines = [
        '| Category | Files |',
        '|---|---:|',
    ]
    for category, title in category_titles:
        group_kind = category.split(':', 1)[1] if ':' in category else None
        if category.startswith('content:'):
            count = len(content_by_kind[group_kind])
        elif category.startswith('size:'):
            count = len(size_by_kind[group_kind])
        else:
            count = counts[category]
        lines.append('| %s | %d |' % (title, count))
    total = (sum(counts.values()) + sum(map(len, content_by_kind.values()))
             + sum(map(len, size_by_kind.values())))
    lines += ['| **Total** | **%d** |' % total]
    for category, title in category_titles:
        lines += [
            '',
        ]
        if category == 'newer':
            revision_columns = max(
                (len(revisions) for _, revisions in rows[category]), default=0
            )
            header = ['Newer SCCS revision in ZEUS - File']
            for _ in range(revision_columns):
                header.extend(['SCCS file', 'WEGA version', 'ZEUS version'])
            lines += [
                '| %s |' % ' | '.join(header),
                '|%s|' % '|'.join(['---'] * len(header)),
            ]
            for path, revisions in rows[category]:
                cells = ['`%s`' % md_cell(path)]
                for name, wega_revision, zeus_revision in revisions:
                    cells.extend([
                        '`%s`' % md_cell(name),
                        format_revision(wega_revision),
                        format_revision(zeus_revision),
                    ])
                cells.extend([''] * (3 * (revision_columns - len(revisions))))
                lines.append('| %s |' % ' | '.join(cells))
        else:
            if category.startswith('content:'):
                category_rows = content_by_kind[category.split(':', 1)[1]]
            elif category.startswith('size:'):
                category_rows = size_by_kind[category.split(':', 1)[1]]
            else:
                category_rows = rows[category]
            count = len(category_rows) if ':' in category else counts[category]
            lines += [
                    '| %s (%d) - File | Details |' % (title, count),
                    '|---|---|',
            ]
            lines.extend(
                '| `%s` | %s |' % (md_cell(path), md_cell(detail))
                for path, detail in category_rows
            )

    with open(output, 'w', encoding='utf-8', newline='\n') as report:
        report.write('\n'.join(lines).rstrip() + '\n')
    counts['content'] = sum(map(len, content_by_kind.values()))
    counts['size_differences'] = sum(map(len, size_by_kind.values()))
    return counts, total


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        'wega_root', nargs='?',
        default=os.path.join(P8000, 'tmp', 'wega31_root')
    )
    parser.add_argument(
        'zeus_root', nargs='?',
        default=os.path.join(P8000, 'tmp', 'zeus321_root')
    )
    parser.add_argument(
        'report', nargs='?',
        default=os.path.join(P8000, 'wega-zeus-root-comparison.md')
    )
    args = parser.parse_args(argv)
    try:
        counts, total = build_report(args.wega_root, args.zeus_root, args.report)
    except (OSError, ValueError) as error:
        parser.error(str(error))
    print('Compared %d files; report: %s' % (total, args.report))
    titles = dict(
        CATEGORIES,
        only_wega=ONLY_WEGA,
        only_zeus=ONLY_ZEUS,
        size_differences='Different file sizes',
    )
    print('Categories: %s' % ', '.join(
        '%s=%d' % (titles[key], value) for key, value in counts.items()
    ))
    return 0


if __name__ == '__main__':
    sys.exit(main())
