"""New cosmetic routes through real HTTP and durable career saves."""
from copy import deepcopy
import base64
import os
import unittest
from unittest.mock import patch
from urllib.parse import quote
import test_operation_boundary as boundary
import test_recovery_http as http
from cs2career.application import ApplicationState
from cs2career.career import Career, skins
from cs2career.services import career_memories as memories, sticker_library as stickers
from cs2career.services.appearance_editor import fingerprint


class StickerFeaturesTests(unittest.TestCase):
    serving=http.RecoveryHttpTests.serving
    request=http.RecoveryHttpTests.request
    career_fixture=http.RecoveryHttpTests.career_fixture

    def setUp(self):
        boundary.OperationTests.setUp(self)
        folder=self.root
        self.root=folder/'save';self.root.mkdir()
        self.stack.enter_context(patch.dict(os.environ,{'CS2CAREER_SAVE_DIR':str(self.root)}))
        (folder/'.career3d-demo.json').write_text('{"kind":"cs2career-godot-demo"}',encoding='utf-8')
        self.stack.enter_context(patch('cs2career.paths.save_root',return_value=self.root))
        self.stack.enter_context(patch('cs2career.league.season.STATE_PATH',self.root/'season.json'))
        self.stack.enter_context(patch.object(Career,'path',return_value=self.root/'career.json'))
        self.state=ApplicationState();self.state.persist();self.career_fixture()
        self.stack.enter_context(patch('tools.career3d_service.read_context',side_effect=lambda state,hour:
            {'start':{'creation_required':False},'calendar':{'revision':state.career.incident_state.get('career3d_service',{}).get('revision',0)}}))
        stock=next(r for r in skins.skin_map().values() if skins._def_of(r)==7)
        self.item=dict(id='inv.900',skin_id=stock['id'],name=stock['name'],slot=stock['slot'],
                       weapon=stock['weapon'],rarity=stock['rarity'],wear=.2,seed=1,stickers=[],source='market')
        self.item.update({'def':skins._def_of(stock),'paint':skins._paint_of(stock)})
        self.state.career.inventory=[deepcopy(self.item)];self.state.persist()
        self.goods,self.ident=next(iter(stickers.catalog()['buff'].items()))

    def test_links_readonly_authenticated_and_invalid_routes_have_json_errors(self):
        before=deepcopy(self.state.career.to_json())
        with self.serving():
            paths=['/api/3d/stickers/import?url='+quote('https://buff.163.com/goods/'+self.goods),
                   '/api/3d/stickers/search?q=Shanghai','/api/3d/appearance/item?id=inv.900','/api/3d/memories']
            for path in paths:
                self.assertEqual(403,self.request(path,authorized=False)[0])
                code,result=self.request(path);self.assertEqual(200,code,result)
            for path in ['/api/3d/stickers/import?url=https://example.invalid',
                         '/api/3d/stickers/search?page=abc','/api/3d/appearance/item?id=missing',
                         '/api/3d/appearance/catalog?def=bad','/api/3d/appearance/preview?def=7&paint=999999']:
                code,result=self.request(path);self.assertEqual(400,code,result);self.assertFalse(result['ok'])
        self.assertEqual(before,self.state.career.to_json())

    def test_native_stickers_durable_export_replay_and_other_item_unchanged(self):
        from tools import career3d_skin_tools as adapter
        config={'skin_tools_enabled':True,'skins_inventory_mode':'career'}
        self.state.career.inventory.append({**deepcopy(self.item),'id':'inv.other'})
        other=deepcopy(self.state.career.inventory[1]);money=self.state.career.money
        with self.serving(),patch.object(adapter,'read_cs2_config',return_value=config):
            code,read=self.request('/api/3d/skin-tools/item?id=inv.900');self.assertEqual(200,code,read)
            body={'id':'inv.900','revision':read['revision'],'schema_version':1,'expected_hash':read['expected_hash'],
                  'stickers':[{'def':self.ident,'slot':0,'schema':0,'wear':.2,'rotation':30,'x':0,'y':0}]}
            code,result=self.request('/api/3d/skin-tools/stickers',body,rid='native-sticker-once');self.assertEqual(200,code,result)
            code,replay=self.request('/api/3d/skin-tools/stickers',body,rid='native-sticker-once');self.assertEqual(200,code,replay)
            self.assertTrue(replay['replayed'])
        fresh=ApplicationState().career
        self.assertEqual(self.ident,skins._item_payload(fresh.inventory[0])['stickers'][0]['def'])
        self.assertEqual(other,fresh.inventory[1]);self.assertEqual(money,fresh.money)

    def test_appearance_full_precision_survives_reload_and_stale_write_is_atomic(self):
        before=self.state.career.money;precise=.12345678901234567
        body=dict(id=self.item['id'],expected_hash=fingerprint(self.item),revision=0,paint=282,wear=precise,seed=321)
        with self.serving():
            code,result=self.request('/api/3d/appearance/save',body,rid='appearance-once');self.assertEqual(200,code,result)
            current=deepcopy(self.state.career.to_json())
            self.assertEqual(400,self.request('/api/3d/appearance/save',body,rid='appearance-stale')[0])
            self.assertEqual(current,self.state.career.to_json())
        fresh=ApplicationState().career
        self.assertEqual(before,fresh.money);self.assertEqual(precise,fresh.inventory[0]['wear'])
        self.assertEqual(282,skins._item_core(fresh.inventory[0])['paint'])
        self.assertEqual(self.item['skin_id'],fresh.inventory[0]['skin_id'])

    def test_qualification_signature_is_once_only_and_keeps_team_snapshot(self):
        state=self.state;state.memories_client=True
        team=state.career.my_team(state.season.teams)
        state.season.events=[{'id':'major-test','name':'Fixture Major','type':'major','field':[team['name']]}]
        before=deepcopy(state.career.incident_state);invite=memories.pending(state)
        self.assertEqual(before,state.career.incident_state);self.assertTrue(memories.pause_reason(state))
        memories.reconcile(state);team['name']='Changed team name'
        # HTTP settlement is separately covered; no tournament fixture internals are required here.
        body={'revision':0,'id':invite['id'],'strokes':[[[.1,.2],[.7,.8]]]}
        memories.command(state,'sign',body);state.persist()
        fresh=ApplicationState();fresh.memories_client=True
        self.assertEqual(invite['team'],memories.autographs(fresh)[0]['team'])
        self.assertFalse(memories.pause_reason(fresh))
        with self.assertRaises(ValueError):memories.command(fresh,'sign',body)

    def test_sketch_placement_and_photo_persist_through_http(self):
        with self.serving():
            code,created=self.request('/api/3d/memories/sketch',{'revision':0,'name':'Fixture','backing':'gold','strokes':[[[.1,.2],[.7,.8]]]},rid='sketch-once')
            self.assertEqual(200,code,created)
            row=memories.projection(self.state)['sketches'][0]
            placement=[{'id':row['id'],'x':.4,'y':.6,'rotation':25,'scale':.2}]
            body={'revision':1,'id':self.item['id'],'expected_hash':fingerprint(self.item),'placements':placement}
            code,result=self.request('/api/3d/memories/attach',body,rid='attach-once');self.assertEqual(200,code,result)
            tiny='iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jRZkAAAAASUVORK5CYII='
            code,result=self.request('/api/3d/memories/photo',{'revision':2,'caption':'Fixture photo','image':'data:image/png;base64,'+tiny},rid='photo-once')
            self.assertEqual(200,code,result)
        fresh=ApplicationState()
        self.assertEqual(placement,fresh.career.inventory[0]['pixel_stickers'])
        self.assertEqual(self.item,{k:v for k,v in fresh.career.inventory[0].items() if k!='pixel_stickers'})
        self.assertEqual('Fixture photo',memories.projection(fresh)['photos'][0]['caption'])

    def test_bad_drawing_and_unowned_placement_rejected(self):
        for value in [[],[[[0,0],[float('nan'),1]]],[[[0,0],[0,0]]]]:
            with self.assertRaises(ValueError):memories.strokes(value)
        with self.serving():
            before=deepcopy(self.state.career.to_json())
            body={'revision':0,'id':self.item['id'],'expected_hash':fingerprint(self.item),'placements':[{'id':'not-owned','x':.5,'y':.5,'rotation':0,'scale':.2}]}
            self.assertEqual(400,self.request('/api/3d/memories/attach',body)[0])
            self.assertEqual(before,self.state.career.to_json())

if __name__=='__main__':unittest.main()
