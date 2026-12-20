"""Source-only cosmetic patch to the original Unity Lua offer panel.
Input must be the authorized, unprotected Lua source. No APK/bundle/security changes.
"""
import argparse, hashlib
from pathlib import Path
SHA='ba064bac206aa7a58bc3d2cdfd7f25ce21ef8226cff13d3f5415816c0980585b'
CREATE='''	local of = {root = root, tabs = {}, qrCells = {}}'''
POEM='''
	-- Same original offer root; a cosmetic default view, not a new window.
	of.originalContents = MakeGroup(kit, root, "offerOriginalContents")
	of.poemContents = MakeGroup(kit, root, "offerPoemContents")
	of.poemMode = true
	local pg = of.poemContents
	kit.MakeSprite(pg, "poemArt", "kvgh_bg_offer_perm", -132, 6, 552, 300, 178, {1, 1, 1, 1})
	kit.MakeSprite(pg, "poemShade", "gs_white", -132, 6, 552, 300, 179, {0.03, 0.05, 0.04, 0.68})
	local verses = {
		"Thân là cao thủ khét gần xa,",
		"Chưởng pháp tung ra sập cả nhà.",
		'Vợ quát một câu: "Ra rửa bát!"',
		"Cúi đầu vâng dạ, chẳng kêu ca.",
	}
	for i, verse in ipairs(verses) do
		kit.MakeLabelCenter(pg, "poemVerse" .. i, -132, 74 - (i - 1) * 40, 510, 32, 21, 181, {0.98, 0.95, 0.86, 1}, verse)
	end
	local _, signature = kit.MakeLabelCenter(pg, "poemSignature", 0, -110, 240, 28, 16, 181, {1.00, 0.86, 0.42, 1}, "Mod by Lưu Vũ")
	if signature then pcall(function() signature.alignment = 3 end) end
	kit.MakeSprite(pg, "poemFooter", "gs_white", -132, -190, 552, 80, 178, {0.07, 0.11, 0.10, 0.94})
	kit.MakeLabelCenter(pg, "poemWish", -132, -190, 520, 32, 16, 181, {0.98, 0.95, 0.86, 1}, "Chúc mọi người chơi game vui vẻ!")
	of.originalContents.GO_active = false
	of.poemContents.GO_active = false
'''
VIEW='''
	if mOffer.poemMode then
		mOffer.originalContents.GO_active = false
		mOffer.poemContents.GO_active = true
		mOffer.hdrTitle.text = "HIỆP KHÁCH GIANG HỒ"
		return
	end
	mOffer.poemContents.GO_active = false
	mOffer.originalContents.GO_active = true
'''
def once(s,a,b):
    if s.count(a)!=1: raise ValueError('Unexpected source anchor')
    return s.replace(a,b,1)
def transform(raw):
    if hashlib.sha256(raw).hexdigest()!=SHA: raise ValueError('Wrong source revision')
    s=raw.decode('utf-8')
    start=s.index('local function EnsureOfferPanel()')
    end=s.index('\n\tmOffer = of',start)
    part=s[start:end]
    # Keep original root, backdrop, cover, header, close and page untouched.
    a=part.index('\n\t-- Thanh Tab ngang')
    content=part[a:]
    for fn in ('MakeButton','MakeSprite','MakeLabelCenter','MakeLabelLeft'):
        content=content.replace('kit.'+fn+'(root,','kit.'+fn+'(of.originalContents,')
    content=content.replace('makeBlock(root,','makeBlock(of.originalContents,')
    part=part[:a]+POEM+content
    if part.count(CREATE)!=1: raise ValueError('Wrong constructor')
    s=s[:start]+part+s[end:]
    anchor='RefreshOfferPanel = function()\n\tif not EnsureOfferPanel() then return end'
    s=once(s,anchor,anchor+VIEW)
    anchor='OpenOfferPanel = function(defaultPlan)\n\tif not EnsureOfferPanel() then return end'
    s=once(s,anchor,anchor+'\n\t-- Explicit existing purchase routes retain original controls and checks.\n\tmOffer.poemMode = not (type(defaultPlan) == "string" and defaultPlan ~= "")')
    # An automatic open must not restore a purchase page from an earlier closed view.
    anchor='if tonumber(msg.open_offer_panel) == 1 then\n\t\t\tif EnsureOfferPanel() then'
    s=once(s,anchor,anchor+'\n\t\t\t\tif not mOffer.root.GO_active then mOffer.poemMode = true end')
    assert s.count('"kvghOfferRoot"')==1 and 'kvghPoemRoot' not in s
    return s.encode('utf-8')
if __name__=='__main__':
    p=argparse.ArgumentParser(); p.add_argument('source',type=Path); p.add_argument('output',type=Path); a=p.parse_args()
    result=transform(a.source.read_bytes())
    with a.output.open('xb') as f:f.write(result)
    print('PASS source-only in-place offer patch',hashlib.sha256(result).hexdigest())
