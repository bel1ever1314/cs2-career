from copy import deepcopy
import unittest
from unittest.mock import patch
from urllib.parse import quote
from cs2career.services import sticker_library as lib
from cs2career.career import skins
from tools import career3d_skin_tools as adapter

class StickerLinkTests(unittest.TestCase):
    def setUp(self):
        self.goods,self.ident=next(iter(lib.catalog()['buff'].items()))
        self.row=lib.kit(self.ident)

    def test_buff_and_steam_resolve_the_same_native_definition_without_network(self):
        with patch('urllib.request.OpenerDirector.open',side_effect=AssertionError('no network')):
            buff=lib.from_link('https://buff.163.com/goods/'+self.goods+'?from=market')
            steam=lib.from_link('https://steamcommunity.com/market/listings/730/'+quote(self.row['market_hash_name'],safe=''))
        self.assertEqual(buff['sticker']['def'],steam['sticker']['def'])
        self.assertEqual(self.row['market_hash_name'],buff['sticker']['market_hash_name'])

    def test_wrong_hosts_items_and_ambiguous_goods_fail_closed(self):
        for url in ('http://buff.163.com/goods/'+self.goods,
                    'https://buff.163.com.evil.invalid/goods/'+self.goods,
                    'https://buff.163.com@127.0.0.1/goods/'+self.goods,
                    'https://buff.163.com:8443/goods/'+self.goods,
                    'https://steamcommunity.com/market/listings/570/Sticker',
                    'https://steamcommunity.com/market/listings/730/AK-47',
                    'https://buff.163.com/market/item_detail?goods_id='+self.goods+'&goods_id=1',
                    'https://buff.163.com/goods/0'):
            with self.subTest(url=url),self.assertRaises(ValueError):lib.from_link(url)

    def test_read_proposal_does_not_mutate_catalog_and_search_is_bounded(self):
        before=deepcopy(self.row)
        output=lib.from_link('https://buff.163.com/goods/'+self.goods)
        output['sticker']['name']='modified client projection'
        self.assertEqual(before,lib.kit(self.ident))
        self.assertLessEqual(len(lib.search()['rows']),60)
        self.assertGreater(lib.search('Shanghai')['total'],0)

    def test_new_definition_survives_native_export_without_price_or_balance_changes(self):
        from test_career3d_skin_tools_http import memory_state,STICKERS,SKINS
        state=memory_state()
        original=deepcopy(state.career.inventory)
        config={'skin_tools_enabled':True,'skins_inventory_mode':'career'}
        base_known=deepcopy(STICKERS)
        def known(row):return lib.augment(base_known,row.get('stickers',[]))
        with patch.object(adapter,'read_cs2_config',return_value=config),patch.object(skins,'skin_map',return_value=SKINS),patch.object(skins,'sticker_catalog_for_item',side_effect=known):
            before=adapter.item_context(state,'fixture')
            result=adapter.apply_stickers(state,{'schema_version':1,'id':'fixture','expected_hash':before['expected_hash'],'revision':4,
                'stickers':[{'def':self.ident,'slot':0,'wear':.2,'rotation':30,'x':.1,'y':.1,'schema':0}]})
            output=skins._item_payload(state.career.inventory[0])
        self.assertEqual(self.ident,output['stickers'][0]['def'])
        self.assertNotEqual(before['expected_hash'],result['expected_hash'])
        self.assertEqual(999_999,state.career.money)
        self.assertEqual(original[1],state.career.inventory[1])
        for key in ('spot','sell','skin_id','wear','seed'):
            self.assertEqual(original[0][key],state.career.inventory[0][key])

if __name__=='__main__':unittest.main()
