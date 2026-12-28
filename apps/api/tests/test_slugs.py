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
