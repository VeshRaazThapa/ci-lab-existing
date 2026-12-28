import pytest

from trail_api.slugs import slugify


@pytest.mark.parametrize(
    ("name", "slug"),
    [("Ridge Walk", "ridge-walk"), ("  Café  Trail! ", "cafe-trail"), ("Loop #7", "loop-7")],
)
def test_slugify(name, slug):
    assert slugify(name) == slug


def test_a_name_without_letters_is_refused():
    with pytest.raises(ValueError):
        slugify("!!!")


def test_is_slug():
    from trail_api.slugs import is_slug

    assert is_slug("ridge-walk") and not is_slug("Ridge Walk") and not is_slug("")
