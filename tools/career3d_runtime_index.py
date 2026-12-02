"""Regenerate offline fingerprints from checksum-pinned official ZIPs.

Pass the complete archives explicitly; never indexes a live game or player data.
Later manifest components own overlapping paths, matching prepare_runtime().
"""
from __future__ import annotations

import argparse
import hashlib
import json
from pathlib import Path
import sys
import zipfile

if __package__ in (None, ''):
    sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from cs2career.cs2 import runtime_compat as compat


def build_index(manifest: dict, archives: list[Path]) -> dict:
    supplied = {compat._hash(path): path for path in archives}
    rows, owners = [], {}
    for component in manifest['components']:
        archive = supplied.get(component['sha256'].lower())
        if archive is None:
            raise ValueError('Missing checksum-verified archive: ' + component['name'])
        if component.get('size') and archive.stat().st_size != component['size']:
            raise ValueError('Archive size mismatch: ' + component['name'])
        files = {}
        with zipfile.ZipFile(archive) as pack:
            for entry, relative in compat._archive_plan(archive, component):
                name = relative.as_posix()
                files[name] = hashlib.sha256(pack.read(entry)).hexdigest()
                owners[name.casefold()] = component['name']
        rows.append({'name': component['name'], 'version': component['version'],
                     'archive_sha256': component['sha256'].lower(), 'files': files})
    for row in rows:
        row['files'] = {name: sha for name, sha in sorted(row['files'].items())
                        if owners[name.casefold()] == row['name']}
        if not row['files']:
            raise ValueError('Component owns no runtime files: ' + row['name'])
    return {'schema_version': 1, 'manifest_sha256': compat._manifest_hash(manifest),
            'components': rows, 'approved_variants': []}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--archive', type=Path, action='append', required=True)
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    result = build_index(compat.load_runtime_manifest(), args.archive)
    args.output.write_text(json.dumps(result, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')
    print(f"Indexed {sum(len(row['files']) for row in result['components'])} official runtime files")


if __name__ == '__main__':
    main()
