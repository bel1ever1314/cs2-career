"""Prepare an isolated local recovery build using existing art and engine files.

Only an explicit empty output directory is written. Never reads saves, installs
into CS2 or uploads a release. Live native verification remains a separate step.
"""
from pathlib import Path
import argparse
import json
import shutil
import sys

if __package__ in (None, ''):
    sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from cs2career.cs2 import runtime_compat as compat
from tools.career3d_package_sources import stage_sources
from tools.package_career3d import freeze_backend, stage_game, archive, launch_cmd, digest, write_json, seal_source_manifest


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--assets-package', required=True, type=Path)
    parser.add_argument('--official-runtime', required=True, type=Path)
    parser.add_argument('--output', required=True, type=Path)
    parser.add_argument('--version', default='1.7.2-standard-20261201.1')
    parser.add_argument('--package-name', default='CS2Career-1.7.2')
    parser.add_argument('--resume-build', action='store_true', help='Resume this isolated, unlaunched build after staging')
    args = parser.parse_args()
    root = Path(__file__).resolve().parents[1]
    base, upstream, output = (p.resolve() for p in (args.assets_package, args.official_runtime, args.output))
    for required in ('engine/Godot.exe', 'game/fonts/ChillRoundF.ttf', 'game/data/media.json'):
        if not (base / required).is_file():
            raise FileNotFoundError(base / required)
    output.mkdir(parents=True, exist_ok=args.resume_build)
    version = args.version
    if Path(args.package_name).name != args.package_name or args.package_name in ('.', '..'):
        raise ValueError('Package name must be a single directory name')
    build = output / 'build'
    source = build / 'source'
    print('Stage recovered source and existing art', flush=True)
    if not args.resume_build:
        report = stage_sources(root, source, version=version, include_external_authoring=False)
        for area in ('media', 'legal'):
            shutil.copytree(root / area, source / area)
        seal_source_manifest(source, report)
    elif json.loads((source / 'SOURCE_STAGE_MANIFEST.json').read_text('utf-8-sig'))['version'] != version:
        raise ValueError('The staged source belongs to a different build')
    print('Freeze updated backend', flush=True)
    backend = build / 'backend/dist/CareerBackend' if args.resume_build else freeze_backend(source, build / 'backend')
    package = output / args.package_name
    package.mkdir(exist_ok=args.resume_build)
    if (package / 'game/runtime').exists():
        raise ValueError('Cannot resume a package that already contains player runtime data')
    shutil.copytree(backend, package / 'backend', dirs_exist_ok=args.resume_build)
    shutil.copytree(base / 'engine', package / 'engine', dirs_exist_ok=args.resume_build)
    for area in ('media', 'legal', 'licenses'):
        shutil.copytree(source / area, package / area, dirs_exist_ok=args.resume_build)
    shutil.copy2(root / 'LICENSE', package / 'LICENSE')
    shutil.copy2(root / 'docs/improver1410-update.txt', package / '更新与启动说明.txt')
    print('Import recovered Godot project', flush=True)
    media = json.loads((base / 'game/data/media.json').read_text('utf-8-sig'))
    if not args.resume_build:
        stage_game(source, package / 'game', package / 'engine/Godot.exe', media, version=version)
    elif not (package / 'godot-import.log').is_file():
        raise ValueError('Godot import must complete before resuming')
    print('Prepare verified offline runtime', flush=True)
    isolated = build / 'compat'
    isolated.mkdir(exist_ok=args.resume_build)
    result = compat.prepare_runtime(isolated, upstream, build / 'not-an-installed-game', allow_download=False)
    prepared = Path(result['mod_dir'])
    mod = package / 'mod'
    mod.mkdir(exist_ok=args.resume_build)
    for path, relative in compat._source_plan(prepared):
        if not compat.bundled_payload_allowed(relative):
            continue
        target = mod.joinpath(*relative.parts)
        compat.io_path(target.parent).mkdir(parents=True, exist_ok=True)
        shutil.copy2(compat.io_path(path), compat.io_path(target))
    (mod / 'overrides').mkdir(exist_ok=True)
    manifest = compat.load_runtime_manifest()
    receipt = {'schema_version': 1, 'revision': manifest['revision'],
               'manifest_sha256': compat._manifest_hash(manifest),
               'components': [{key: row[key] for key in ('name', 'version')} for row in manifest['components']],
               'files': {rel.as_posix(): digest(path) for path, rel in compat._source_plan(mod)}}
    write_json(package / compat.RECEIPT, receipt)
    compat.validate_bundled_runtime(mod)
    for name in ('开始游戏.cmd', 'Launch-CS2Career.cmd'):
        (package / name).write_bytes(launch_cmd(bundled=True).encode('ascii'))
    (package / '兼容显卡启动.cmd').write_bytes(launch_cmd(bundled=True, compatibility=True).encode('ascii'))
    print('Archive corresponding recovery source and test package', flush=True)
    (package / 'source').mkdir(exist_ok=args.resume_build)
    archive(source, package / 'source/CS2Career-3D-source.zip', 'CS2Career-source')
    versions = {component['name']: component['version'] for component in manifest['components']}
    report = {'version': version, 'source_baseline': '77b8707a5f59330236040c41a49dc9905f71151b',
              'edition': 'standard', 'gun_workshop': False,
              'bot_improver': versions['CS2 Bot Improver'], 'counterstrikesharp': versions['CounterStrikeSharp'],
              'metamod': versions['Metamod'], 'target_cs2_client': manifest['game_build'],
              'cs2_news_date': manifest.get('cs2_news_baseline', {}).get('date', ''),
              'compiled_plugins': ['CareerMatch', 'BotBuy', 'BotAimImprover', 'BotState', 'NadeSystem'],
              'live_cs2_test': False,
              'save_imported': False, 'remote_server_mode': False, 'github_published': False,
              'runtime_files': len(receipt['files'])}
    write_json(package / 'BUILD_STATUS.json', report)
    zip_path = output / (args.package_name + '.zip')
    archive(package, zip_path, package.name)
    write_json(output / 'PACKAGE.json', {**report, 'zip': zip_path.name,
                                      'bytes': zip_path.stat().st_size, 'sha256': digest(zip_path)})
    print(json.dumps({'directory': str(package), 'zip': str(zip_path), 'bytes': zip_path.stat().st_size}, ensure_ascii=False), flush=True)


if __name__ == '__main__':
    main()
