"""Build AlifboX Sans from Inter 4.1 variable fonts.

Usage: python build.py InterVariable.ttf InterVariable-Italic.ttf
Needs: fonttools, brotli. Writes the .ttf and .woff2 files next to this script.
"""
import sys
from pathlib import Path

from fontTools import subset
from fontTools.ttLib import TTFont

OUT = Path(__file__).resolve().parent
VERSION = '1.000'

# Uzbek Latin, 1995 and 2026 spelling, plus the punctuation and symbols Uzbek texts use.
RANGES = [
    (0x0020, 0x007E), (0x00A0, 0x00FF), (0x0100, 0x017F),  # Basic Latin, Latin-1, Latin Extended-A
    (0x01E6, 0x01E7), (0x0218, 0x021B),  # Ǧ ǧ Ș ș Ț ț: input variants the converter accepts
    (0x02BB, 0x02BC), (0x02C6, 0x02C7), (0x02D8, 0x02DD),  # ʻ ʼ and spacing accents
    (0x0300, 0x0308), (0x030A, 0x030C), (0x0326, 0x0328),  # combining marks for decomposed text
    (0x2009, 0x200D), (0x2010, 0x2015), (0x2018, 0x201E), (0x2020, 0x2022), (0x2026, 0x2026),
    (0x202F, 0x2030), (0x2032, 0x2033), (0x2039, 0x203A), (0x2044, 0x2044), (0x20AC, 0x20AC),
    (0x2116, 0x2116), (0x2122, 0x2122), (0x2190, 0x2199), (0x2212, 0x2212), (0x2248, 0x2248),
    (0x2260, 0x2260), (0x2264, 0x2265),
]
UNICODES = sorted({c for a, b in RANGES for c in range(a, b + 1)})
REQUIRED = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyzÖöÇçĞğŞşʻʼ‘’ȘșǦǧ«»“”„–—…№0123456789→↗"


def build(source, style):
    font = TTFont(source)
    options = subset.Options()
    # Defaults (kern, liga, mark, locl, rvrn...) plus number and case forms; Inter's cv/ss style sets are dropped to cut ~30%.
    options.layout_features += ['case', 'tnum', 'pnum', 'zero', 'ordn', 'sups', 'subs', 'sinf']
    options.name_IDs = ['*']
    options.name_languages = ['*']
    options.notdef_outline = True
    subsetter = subset.Subsetter(options)
    subsetter.populate(unicodes=UNICODES)
    subsetter.subset(font)

    italic = style == 'Italic'
    ps = 'AlifboXSans' + ('-Italic' if italic else '')
    name = font['name']
    name.removeNames(platformID=1)
    for name_id, value in {
        0: 'Copyright 2016 The Inter Project Authors. Copyright 2026 AlifboX authors: subset and renamed for Uzbek Latin.',
        1: 'AlifboX Sans',
        2: style,
        3: f'{VERSION};ALBX;{ps}',
        4: 'AlifboX Sans' + (' Italic' if italic else ''),
        5: f'Version {VERSION}; based on Inter 4.001',
        6: ps,
        8: 'AlifboX',
        11: 'https://github.com/okilzhon/Alifbox-Yangi-uzbek-alifbosi',
        25: 'AlifboXSans' + ('Italic' if italic else ''),
    }.items():
        name.setName(value, name_id, 3, 1, 0x409)
    for record in name.names:
        assert 'Inter Variable' not in str(record), record

    cmap = font.getBestCmap()
    missing = [ch for ch in REQUIRED if ord(ch) not in cmap]
    assert not missing, missing
    assert [a.axisTag for a in font['fvar'].axes] == ['opsz', 'wght']

    stem = 'AlifboxSans-Variable' + ('-Italic' if italic else '')
    font.flavor = None
    font.save(OUT / f'{stem}.ttf')
    font.flavor = 'woff2'
    font.save(OUT / f'{stem}.woff2')
    print(stem, len(cmap), 'characters')


if __name__ == '__main__':
    build(sys.argv[1], 'Regular')
    build(sys.argv[2], 'Italic')
