"""Needs a real MySQL (never SQLite). Skipped unless TEST_DATABASE_URL is set.

Step 2 fills this in: create tenants A and B with brands, assets, jobs, then prove that
TenantRepo(A) can never read, list or fetch by public_id any row of tenant B.
"""
import os

import pytest

pytestmark = pytest.mark.skipif(not os.getenv("TEST_DATABASE_URL"), reason="needs real MySQL")


def test_tenant_a_cannot_see_tenant_b():
    pytest.skip("implemented in Step 2")
