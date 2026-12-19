local mPoemRoot = nil
local function ClosePoemPanel()
    if mPoemRoot and JXM.Check(mPoemRoot) then
        pcall(JXM.PlaySoundByID, 13)
        mPoemRoot.GO_active = false
    end
end

_G.KvghOpenPoemPanel = function()
    local kit = _G.KvghUIKit
    if not kit or not kit.Init or not kit.Init() then return end
    local parentGo = kit.Root and kit.Root()
    if not parentGo or not JXM.Check(parentGo) then return end
    if not mPoemRoot or not JXM.Check(mPoemRoot) then
        local root = MakeGroup(kit, parentGo, "kvghPoemRoot")
        local pnl = root:GO_AddMissingComponent("UIPanel")
        if pnl then pcall(function() pnl.depth = 175 end) end
        root:GO_SetLocalPosition(0, 0, 0)
        kit.MakeButton(root, "poemBackdrop", "gs_white", 0, 0, 1600, 960, 175, {0.03, 0.05, 0.04, 0.76}, ClosePoemPanel)
        kit.MakeButton(root, "poemCover", "qb_book_cover", 0, 0, 720, 550, 176, {1, 1, 1, 1}, function() end)
        kit.MakeLabelCenter(root, "poemHeader", 0, 240, 560, 24, 17, 178, {0.98, 0.90, 0.70, 1}, "HIỆP KHÁCH GIANG HỒ")
        kit.MakeButton(root, "poemClose", "qb_ico_close", 328, 240, 34, 34, 180, {1, 1, 1, 1}, ClosePoemPanel)
        kit.MakeSprite(root, "poemPage", "qb_page_r", 0, -14, 664, 456, 177, {1, 1, 1, 1})
        kit.MakeSprite(root, "poemArt", "kvgh_bg_offer_perm", 0, 40, 628, 320, 178, {1, 1, 1, 1})
        kit.MakeSprite(root, "poemShade", "gs_white", 0, 40, 628, 320, 179, {0.03, 0.05, 0.04, 0.60})
        local verses = {
            "Thân là cao thủ khét gần xa,",
            "Chưởng pháp tung ra sập cả nhà.",
            'Vợ quát một câu: "Ra rửa bát!"',
            "Cúi đầu vâng dạ, chẳng kêu ca.",
        }
        for i, verse in ipairs(verses) do
            kit.MakeLabelCenter(root, "poemVerse" .. i, 0, 112 - (i - 1) * 38, 580, 32, 21, 181, {0.98, 0.95, 0.86, 1}, verse)
        end
        local _, signature = kit.MakeLabelCenter(root, "poemSignature", 165, -86, 250, 28, 16, 181, {1.00, 0.86, 0.42, 1}, "Mod by Lưu Vũ")
        if signature then pcall(function() signature.alignment = 3 end) end
        kit.MakeSprite(root, "poemFooter", "gs_white", 0, -170, 628, 74, 178, {0.07, 0.11, 0.10, 0.94})
        kit.MakeLabelCenter(root, "poemWish", 0, -170, 600, 32, 16, 181, {0.98, 0.95, 0.86, 1}, "Chúc mọi người chơi game vui vẻ!")
        mPoemRoot = root
    end
    pcall(JXM.PlaySoundByID, 12)
    mPoemRoot.GO_active = true
end
