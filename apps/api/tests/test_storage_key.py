import pytest

from app.core.storage_key import (
    InvalidStorageKey,
    belongs_to_tenant,
    build_storage_key,
    validate_storage_key,
)


def test_build_and_validate():
    k = build_storage_key("01ARZ3NDEKTSV4RRFFQ69G5FAV", "2026-12", "source_video", "01BX5ZZKBKACTAV9WEVGEMMVRZ", "mp4")
    assert k == "tenants/01arz3ndektsv4rrffq69g5fav/2026-12/source_video/01bx5zzkbkactav9wevgemmvrz.mp4"
    assert belongs_to_tenant(k, "01ARZ3NDEKTSV4RRFFQ69G5FAV")
    assert not belongs_to_tenant(k, "01BX5ZZKBKACTAV9WEVGEMMVRZ")


@pytest.mark.parametrize("bad", ["/etc/passwd", "a/../b.mp4", "A/B.mp4", "a b.mp4", "a//b.mp4", "x" * 300 + ".mp4", "a/b.exe", "http://x/y.mp4"])
def test_rejects_bad_keys(bad):
    with pytest.raises(InvalidStorageKey):
        validate_storage_key(bad)
