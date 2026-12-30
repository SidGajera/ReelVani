"""Worker-side transaction-scoped RLS context helper (never imports apps/api)."""
import uuid

RLS_SETTING = "app.business_id"
SET_BUSINESS_CONTEXT_SQL = "SELECT set_config(:key, :val, true)"


def normalize_business_id(business_id: uuid.UUID | str) -> str:
    """Validate and normalize a business UUID before binding app.business_id."""
    return str(uuid.UUID(str(business_id)))
