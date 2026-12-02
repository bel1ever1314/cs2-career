"""Resolve native sticker IDs already used on inventory items and legacy loadouts."""
from functools import lru_cache
import gzip
import json

from cs2career.paths import data_file


@lru_cache(maxsize=1)
def _saved_kits():
    with gzip.open(data_file("saved_sticker_kits.json.gz"), "rt", encoding="utf-8") as stream:
        return json.load(stream)["kits"]


def augment(known, attachments):
    """Expose only trusted kit definitions needed to validate this item."""
    if not isinstance(attachments, list) or not attachments:
        return known
    present = {row["def"] for row in known["stickers"]}
    extra = []
    for attachment in attachments:
        if not isinstance(attachment, dict):
            continue
        kit_id = attachment.get("def")
        if type(kit_id) is not int or kit_id in present:
            continue
        names = _saved_kits().get(str(kit_id))
        if names:
            extra.append({"def": kit_id, "name": names[0], "name_en": names[1]})
            present.add(kit_id)
    return {**known, "stickers": [*known["stickers"], *extra]} if extra else known
