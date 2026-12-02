"""Career keepsakes and enhanced-edition save compatibility in the standard game."""
from copy import deepcopy
import os
import unittest
from unittest.mock import patch
import test_operation_boundary as boundary
import test_recovery_http as http
from cs2career.application import ApplicationState
from cs2career.career import Career, skins
from cs2career.services import career_memories as memories


class CareerMemoryTests(unittest.TestCase):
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

    def test_workshop_routes_are_gone_but_keepsakes_still_open(self):
        with self.serving():
            for path in ("/api/3d/appearance/item?id=inv.900", "/api/3d/appearance/catalog",
                         "/api/3d/appearance/preview", "/api/3d/appearance/import",
                         "/api/3d/stickers/search", "/api/3d/stickers/import", "/api/3d/stickers/image"):
                with self.subTest(path=path):
                    self.assertEqual(404, self.request(path)[0])
            for path in ("/api/3d/appearance/save", "/api/3d/memories/attach"):
                with self.subTest(path=path):
                    self.assertEqual(404, self.request(path, {"revision": 0})[0])
            self.assertEqual(403, self.request("/api/3d/memories", authorized=False)[0])
            self.assertEqual(200, self.request("/api/3d/memories")[0])

    def test_enhanced_save_preserves_paint_native_sticker_and_sketch_layout(self):
        # This kit was outside the original small set. The standard edition must
        # still validate its exact placement when exporting an old equipped item.
        kit = 10111
        self.assertNotIn(kit, {row["def"] for row in skins.sticker_catalog()["stickers"]})
        row = self.state.career.inventory[0]
        sticker = {"def": kit, "slot": 0, "schema": 0, "wear": .2, "rotation": 30, "x": 0, "y": 0}
        row.update(appearance_paint=282, paint=282, wear=.123456789, seed=321, stickers=[sticker],
                   pixel_stickers=[{"id": "old-sketch", "x": .4, "y": .6, "rotation": 25, "scale": .2}])
        before = deepcopy(row)
        self.state.persist()
        restored = ApplicationState().career.inventory[0]
        payload = skins._item_payload(restored)
        self.assertEqual((282, .123456789, 321), (payload["paint"], payload["wear"], payload["seed"]))
        self.assertEqual(kit, payload["stickers"][0]["def"])
        self.assertEqual(30, payload["stickers"][0]["rotation"])
        self.assertEqual(before, restored)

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


    def test_sketch_and_photo_persist_through_http(self):
        with self.serving():
            sketch = {"revision": 0, "name": "Fixture", "backing": "gold", "strokes": [[[.1,.2],[.7,.8]]]}
            self.assertEqual(200, self.request("/api/3d/memories/sketch", sketch, rid="sketch-once")[0])
            tiny = "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+jRZkAAAAASUVORK5CYII="
            photo = {"revision": 1, "caption": "Fixture photo", "image": "data:image/png;base64," + tiny}
            self.assertEqual(200, self.request("/api/3d/memories/photo", photo, rid="photo-once")[0])
        state = ApplicationState()
        self.assertEqual("Fixture", memories.projection(state)["sketches"][0]["name"])
        self.assertEqual("Fixture photo", memories.projection(state)["photos"][0]["caption"])
        self.assertEqual(self.item, state.career.inventory[0])

    def test_invalid_drawing_rejected(self):
        for value in [[], [[[0,0],[float("nan"),1]]], [[[0,0],[0,0]]]]:
            with self.assertRaises(ValueError):
                memories.strokes(value)


if __name__ == "__main__":
    unittest.main()
