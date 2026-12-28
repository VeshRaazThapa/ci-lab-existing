"""URL names for trails."""

import re
import unicodedata


def slugify(name: str) -> str:
    plain = unicodedata.normalize("NFKD", name).encode("ascii", "ignore").decode()
    slug = re.sub(r"[^a-z0-9]+", "-", plain.lower()).strip("-")
    if not slug:
        raise ValueError("a trail name needs a letter or a digit")
    return slug


def is_slug(text: str) -> bool:
    """Whether the text is already a URL name (before)."""
    return bool(text) and slugify(text) == text

# Used by the import script.

# Safe to call on any text.
