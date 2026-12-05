# -*- coding: utf-8 -*-
"""Proposals that are a working flow, not a set of drawings: a folder of proposals/ with flow.py, flow.js and flow.css.
player.py calls it in three places: `add` (the boards), `head` (the look) and `script` (the behaviour). Every word is
read again at each build.
"""
import importlib.util
import json
import os

import build

HERE = os.path.dirname(os.path.abspath(__file__))
FLOWS = []


def read(*parts):
    with open(os.path.join(*parts), encoding='utf-8') as f:
        return f.read()


def add(catalog, data, templates, screens):
    """Puts each flow's boards, states, paths and replaced screens into the player's data."""
    for entry in catalog['proposals']:
        folder = os.path.join(HERE, *entry['source'].split('/'))
        source = os.path.join(folder, 'flow.py')
        if not os.path.exists(source) or entry['state'] == build.BUILT:
            continue
        spec = importlib.util.spec_from_file_location('flow_' + entry['id'].replace('-', '_'), source)
        module = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(module)
        flow = module.build(folder)
        FLOWS.append(dict(flow, folder=folder))
        data['boards'].update(flow['boards'])
        templates += flow['templates']
        data['replaces'].update((app, board) for app, board in flow['replaces'].items() if app in screens)
        data['parent'].update(flow['parent'])
        first = sum(1 for g in data['groups'] if g.get('new'))
        data['groups'][first:first] = flow['groups']
        data['paths'][0:0] = flow['paths']


def head():
    return ''.join(f'<style>\n{read(f["folder"], "flow.css")}</style>\n{f["sprite"]}' for f in FLOWS)


def script():
    out = ''
    for f in FLOWS:
        packed = json.dumps(f['data'], ensure_ascii=False, separators=(',', ':')).replace('</', '<\\/')
        out += f'<script type="application/json" id="lv-data">{packed}</script>\n<script>\n{read(f["folder"], "flow.js")}</script>\n'
    return out
