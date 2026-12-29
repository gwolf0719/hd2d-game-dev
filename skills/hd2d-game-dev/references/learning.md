# HD-2D 遊戲製作教學路線

第一次做，先看角色、地圖、運鏡三段，再用一間可進出的屋子驗收。已有原型就直接選卡住的問題。每項練習都能用自己的世界觀與素材完成。

## 先動手做一條街

| 順序 | 教學與建議看片段 | 做完後親手驗證 |
|---|---|---|
| 1 · 抓製作範圍 | Agent 煉金術士《不會寫遊戲，怎麼用 AI 做出一款武俠像素遊戲？》繁中。[01:43 八向角色](https://www.youtube.com/watch?v=HAKApqkfoBQ&t=103s)、[03:02 固定攤位](https://www.youtube.com/watch?v=HAKApqkfoBQ&t=182s)、[08:09 畫面驗收](https://www.youtube.com/watch?v=HAKApqkfoBQ&t=489s) | 拿一名角色、一件固定道具和一間店測轉鏡。轉身看配件，側看道具，進門看遮擋。最後列出影響最大的三項問題。 |
| 2 · 角色能走 | Clecio Espindola GameDev，Godot 4.5，葡語。[03:27 角色節點](https://www.youtube.com/watch?v=COxi2hRbdvA&t=207s)、[06:25 腳底與碰撞](https://www.youtube.com/watch?v=COxi2hRbdvA&t=385s)、[13:24 停步朝向](https://www.youtube.com/watch?v=COxi2hRbdvA&t=804s) | 從固定鏡頭四向開始，再加轉鏡和斜向。影片 12:52 的速度口述需留意，`move_and_slide()` 使用每秒速率，水平速度不用再乘 `delta`。可對照[繁中移動教學](https://docs.godotengine.org/zh-tw/4.x/getting_started/first_3d_game/03.player_movement_code.html)。 |
| 3 · 地圖能通行 | 同作者 Godot 4.6 場景篇，葡語。[01:22 地磚](https://www.youtube.com/watch?v=mJ30LPRrTjA&t=82s)、[05:10 匯出 MeshLibrary](https://www.youtube.com/watch?v=mJ30LPRrTjA&t=310s)、[05:40 貼圖遺失](https://www.youtube.com/watch?v=mJ30LPRrTjA&t=340s)、[07:36 位移修正](https://www.youtube.com/watch?v=mJ30LPRrTjA&t=456s)、[11:54 掉穿地板](https://www.youtube.com/watch?v=mJ30LPRrTjA&t=714s) | 用兩格平地和一段坡走上高台。材質先存入網格資源。重匯時檢查展示用變換、格距及碰撞層。以[官方 GridMap 步驟](https://docs.godotengine.org/en/stable/tutorials/3d/using_gridmaps.html)核對。 |
| 4 · 轉動鏡頭 | Gamedev Aki《HD-2D Style in Godot 4.1》，英語。[04:06 鏡頭](https://www.youtube.com/watch?v=ZM9e2yKaybg&t=246s)、[05:11 輸入與鏡頭方向](https://www.youtube.com/watch?v=ZM9e2yKaybg&t=311s)、[08:12 樹木材質](https://www.youtube.com/watch?v=ZM9e2yKaybg&t=492s)、[10:28 景深](https://www.youtube.com/watch?v=ZM9e2yKaybg&t=628s) | 在同一個路口將鏡頭轉四次直角。每次按「右」都要往畫面右側走。轉到最大角度檢查樹和屋簷。 |

## 針對畫面症狀補課

| 症狀 | 建議先看 | 可重做的小實驗 |
|---|---|---|
| 人物遠看糊、近看有色塊 | Wabsa Studios，Godot 4.3+，英語。[04:04 精靈取樣](https://www.youtube.com/watch?v=t26dp3_NhAc&t=244s)、[06:21 Pixel Size](https://www.youtube.com/watch?v=t26dp3_NhAc&t=381s) | 只調一名 AnimatedSprite3D 的過濾，再查[匯入壓縮與 Detect 3D](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_images.html#detect-3d)。把近景靜止與遠景移動一起看。 |
| 腳步像滑行或跛腳 | Manning Krull 的[低解析度角色走路示範](https://manningkrull.com/__pixel-art/walking.php)，比較 2、4、8 幀。另一篇 [Final Boss Blues](https://finalbossblues.com/walk-cycles-p1/) 解釋交叉姿勢 | 只看同一隻腳從接地到離地。再對照角色移速與步幅。增加幀數前先找錯誤接地點。 |
| 想讓整個世界都有像素顆粒 | Wabsa Studios，Godot 4.4，英語。[00:25 SubViewport](https://www.youtube.com/watch?v=gcdYZzAqkJ0&t=25s)、[02:01 放大取樣](https://www.youtube.com/watch?v=gcdYZzAqkJ0&t=121s) | 比較低解析度世界與原生解析度 3D 背景，只選符合美術目標的一種。保留清晰文字，測滑鼠點選和慢速橫移。 |
| 地圖空曠或落葉跟著鏡頭貼住 | Gamedev Aki，Godot 4.0，英語。[02:40 立牌道具](https://www.youtube.com/watch?v=A7txKkBkgXg&t=160s)、[03:42 飄落粒子](https://www.youtube.com/watch?v=A7txKkBkgXg&t=222s) | 做局部落葉和一件有體積的道具。繞過兩者檢查空間感。舊版介面用目前的引擎文件核對。 |

## 從開發團隊學構圖與戰鬥

**Unreal Fest Europe 2019 的 HD-2D 開發演講**有[官方介紹](https://www.unrealengine.com/events/unreal-fest-europe-2019/the-fusion-of-nostalgia-and-novelty-in-the-development-of-octopath-traveler?lang=en-US)。底下是可以在 Godot 重做的比較練習，原片使用 UE4。

- [08:13 視角](https://www.youtube.com/watch?v=K6wW0pO08LE&t=493s)和[10:18 室內切換](https://www.youtube.com/watch?v=K6wW0pO08LE&t=618s)。縮窄視角時把鏡頭拉遠，維持人物螢幕高度。進門逐步切換光源、鏡位和牆面，先保留物理身高。
- [15:21 貼圖與光向](https://www.youtube.com/watch?v=K6wW0pO08LE&t=921s)和[22:37 世界座標貼圖](https://www.youtube.com/watch?v=K6wW0pO08LE&t=1357s)。檢查烘在素材裡的陰影與主光是否一致，再看不同角度的地磚接縫。
- [23:37 遮擋](https://www.youtube.com/watch?v=K6wW0pO08LE&t=1417s)。走到地圖最邊緣，確認遮罩中心還跟著角色。可與直接隱藏前牆比較。
- [29:13 模糊成本](https://www.youtube.com/watch?v=K6wW0pO08LE&t=1753s)和[31:04 遠景方案](https://www.youtube.com/watch?v=K6wW0pO08LE&t=1864s)。在同一路段比較關閉、遠景、遠近景三種模式。用[渲染器表](https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html)確認支援範圍。
- [32:09 集氣打光](https://www.youtube.com/watch?v=K6wW0pO08LE&t=1929s)。搭配 Unreal Engine [Project Spotlight 訪談 01:39](https://www.youtube.com/watch?v=pZk-wiwxpU0&t=99s)和[續作團隊訪談](https://www.unrealengine.com/developer-interviews/octopath-traveler-ii-builds-a-bigger-bolder-world-in-its-stunning-hd-2d-style)，讓一次命中短暫照亮環境，保留角色和結果的可讀性。

## 三個 GitHub 專案，從哪裡讀起

| 原始碼 | 值得讀的地方 | 移植時留意 |
|---|---|---|
| Godot 官方 3D Sprites | [角色移動](https://github.com/godotengine/godot-demo-projects/blob/64e8cd6dd1495acf1dfa1461d632b9b18abeab0e/3d/sprites/scripts/player.gd#L9-L27)、[旋轉鏡頭](https://github.com/godotengine/godot-demo-projects/blob/64e8cd6dd1495acf1dfa1461d632b9b18abeab0e/3d/sprites/scripts/3d_sprites.gd#L25-L54)與[透明精靈](https://github.com/godotengine/godot-demo-projects/blob/64e8cd6dd1495acf1dfa1461d632b9b18abeab0e/3d/sprites/3d_sprites.tscn#L497-L534) | 範例直接移動 Node3D。要進行碰撞與相機相對操作時，另接物理控制器。專案授權和[角色素材聲明](https://github.com/godotengine/godot-demo-projects/blob/64e8cd6dd1495acf1dfa1461d632b9b18abeab0e/3d/sprites/textures/small_8_direction_characters.LICENSE.md)分開查。 |
| Return7-T《森語旅人》 | [城鎮鏡位](https://github.com/Return7-T/whisperwood-travelers/blob/4ced7dd5d718f4f9998b697e700cb65f76b3debd/godot_project/scenes/Town.tscn#L10-L32)、[人物與剪影同步](https://github.com/Return7-T/whisperwood-travelers/blob/4ced7dd5d718f4f9998b697e700cb65f76b3debd/godot_project/scripts/exploration/party_controller.gd#L53-L115)、[軸向追焦](https://github.com/Return7-T/whisperwood-travelers/blob/4ced7dd5d718f4f9998b697e700cb65f76b3debd/godot_project/scripts/core/hd2d_camera_rig.gd#L66-L93)、[遮擋剪影](https://github.com/Return7-T/whisperwood-travelers/blob/4ced7dd5d718f4f9998b697e700cb65f76b3debd/godot_project/shaders/occluded_silhouette.gdshader#L13-L44) | 4.8 案例。視角 24.5°、俯角 29°、距離 26.5 配合其世界尺度。比較角色離開畫面中心時的效果。[專案說明](https://github.com/Return7-T/whisperwood-travelers/blob/4ced7dd5d718f4f9998b697e700cb65f76b3debd/README.md#L41-L46)對程式、角色及其餘素材分列使用條件。 |
| Return7-T HD-2D 地圖工坊 | [坡面、淨空與鏡頭分區](https://github.com/Return7-T/hd2d-world-builder/blob/8d5004738401c7059b8a307de8f759d4f049c888/skills/hd2d-world-builder/templates/godot/preview.gd#L87-L149)、[遮擋預覽](https://github.com/Return7-T/hd2d-world-builder/blob/8d5004738401c7059b8a307de8f759d4f049c888/skills/hd2d-world-builder/templates/godot/preview.gd#L189-L210) | 用來理解地圖白模和通行測試。正式場景要再驗碰撞、洞口誤判與大量物件的效能。 |

## Godot 4.8 的進階練習

先看[版本重點](https://godotengine.org/releases/4.8/)與[升級差異](https://docs.godotengine.org/en/stable/tutorials/migrating/upgrading_to_godot_4.8.html)。在獨立場景按[官方 Trail3D 教學](https://docs.godotengine.org/en/4.8/tutorials/3d/using_trail_3d.html)做一個有刃尖掛點的揮擊。比較依時間或長度保留的殘影，測試中斷與傳送。再看[環境與後製](https://docs.godotengine.org/en/stable/tutorials/3d/environment_and_post_processing.html)和[3D 效能調整](https://docs.godotengine.org/en/stable/tutorials/performance/optimizing_3d_performance.html)，保留在目標裝置能穩定運行的組合。

資料核對於 2026 年 12 月 29 日。影片依公開字幕、部分自動字幕與說明欄整理，時間點供定位。GitHub 依連結版本靜態查讀。練習是將原理轉為自己的實作，未收錄第三方遊戲程式、素材或影音。
