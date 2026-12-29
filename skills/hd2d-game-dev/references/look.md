# 光影、戰鬥演出與效能

## 先決定目標裝置能顯示什麼

依專案實際執行的渲染器核對[官方功能表](https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html)。記錄裝置、解析度、視窗比例與幀率目標。主場景先在最低支援等級建立可讀的明暗和構圖，避免關掉效果後看不清道路。

| Godot 4 渲染器 | 可先測 | 退化方案 |
|---|---|---|
| Forward+ | 主光、動態陰影、材質、深度霧、景深，視需求加入體積霧 | 先縮減大面積透明層和投影光源，分測霧及模糊成本 |
| Mobile | 深度霧、有限動態光、必要時遠景景深 | 不依賴體積霧，測實機發熱後的持續幀時間 |
| Compatibility，含一般 Web 匯出 | 主光、深度霧、烘焙或手工設計的遠近明暗 | 內建景深和體積霧不可用，調整遠景反差、前景位置和局部細節 |

透明背景 viewport 無法使用內建景深。相機的 Environment 或 Attributes 可能覆蓋世界設定。若編輯器和執行畫面不一樣，先辨別預覽光源、實際 WorldEnvironment 和當前相機。

## 同鏡位逐層比較

先保存基準，鎖定鏡頭、時段、角色動作、曝光與輸出大小。每次只動一類設定，保留能說明差異的前後畫面。

1. **材質與尺度。** 人物先用 `TEXTURE_FILTER_NEAREST`，檢查匯入後的壓縮是否破壞邊緣。3D 偵測可能改變壓縮和 mipmap。地面、瓦片與樹葉以移動時閃爍程度決定 mipmap 和過濾，遠景可優先試最近鄰加 mipmap。圖集留邊。檢查跨網格像素密度與縫隙。靜態連續地面可測世界座標取樣，會移動的物件改用局部 UV。
2. **受光與接地。** 先用一盞主光和適量環境光。比較 `shaded` 開關與貼圖原有明暗，避免同一臉上出現兩組互斥陰影。硬邊透明試 `ALPHA_CUT_DISCARD`，需要半透明時試 `ALPHA_CUT_OPAQUE_PREPASS`。比較髮梢、葉片交錯、地面陰影和成本。開 billboard 又開投影時，在多相機下檢查錯向，必要時由獨立代理投影或使用已有的接觸陰影素材。
3. **前中後景。** 先用道路亮度、輪廓和高度建立層次，再按需要加霧、景深和色調。近處欄杆可柔化，主角、互動物和可走格需保持清楚。先試只模糊遠景，角色在地圖邊界也要對焦。檢查白天是否整片泛灰、夜晚燈光是否疊成亮柱。
4. **色彩與特效。** 依專案允許的色票設計。讓互動狀態同時有形狀、位置或文字線索。保留命中前、命中、餘波三張畫面，找過曝、輪廓消失及傷害數字誤讀。HUD 與文字維持目標顯示解析度。若採低解析度 SubViewport，另核對滑鼠、觸控、遮罩與實際畫面之間的座標轉換。

## 把演出接到遊戲事件

先做一個無特效、可重播的動作，記錄開始、命中、結束或取消三個時機。比較相同輸入下演出前後的傷害、狀態變化與回合推進次數。

| 階段 | 表現 | 驗收 |
|---|---|---|
| 預備 | 目標與作用範圍先可見。需要時小幅推近，保留出手者和受擊者 | 觀眾能判斷方向與威脅，鏡頭不穿牆 |
| 命中 | 用同一事件驅動反應幀、音效、短時點光與必要的停頓。點光只影響附近，先關閉次要投影 | 看清誰打中誰。效果投到地面，數字與實際變化一致 |
| 收束 | 還原 FOV、焦點、輸入、燈光與時間倍率，回收臨時節點 | 連打、跳過、中斷、倒地或切場後無殘光、殘影與重複判定 |

旋轉戰場時，攻擊方向、背擊與範圍由世界座標或格位計算。畫面轉向和攝影機晃動僅處理顯示。提供可減少晃動和閃光的演出設定。非戰鬥玩法可用開門、熄燈、敲鐘等事件驗證同樣的光聲節奏。

**4.8 可選項。** 揮擊軌跡可隨武器掛點試 [Trail3D](https://docs.godotengine.org/en/4.8/tutorials/3d/using_trail_3d.html)。檢查軌跡生成隨掛點移動，單純換角色圖幀不會帶動掛點。攻擊有效期結束停發，讓舊軌跡消退，重新啟用會清空原軌跡。傳送和連擊各測一次。支援 4.7 時保留原粒子或動畫方案，避免共用腳本直接宣告 4.8 專屬型別。版本遷移另查[官方變更](https://docs.godotengine.org/en/stable/tutorials/migrating/upgrading_to_godot_4.8.html)，尤其是透明通道後讀深度與環境遮蔽差異。

## 量測依據

選城鎮人群、交疊樹冠、戰鬥最亮瞬間，固定路徑與暖機時間，取同一長度的 CPU／GPU 幀時間分布和繪製呼叫。60 FPS 每幀約 16.7 ms，30 FPS 約 33.3 ms。先停用昂貴效果逐一比較，再決定降級順序。遠景重複模型可分區採 MultiMesh，保留可單獨互動或隱藏的物件。錄影或同步讀回畫面的成本與純跑效能分開測。實機缺席時明列未驗證。

延伸閱讀有 [Godot 圖片匯入](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_images.html)、[環境與後製](https://docs.godotengine.org/en/stable/tutorials/3d/environment_and_post_processing.html)、[景深條件](https://docs.godotengine.org/en/stable/classes/class_cameraattributespractical.html)、[3D 效能](https://docs.godotengine.org/en/stable/tutorials/performance/optimizing_3d_performance.html)與[戰鬥打光訪談](https://www.unrealengine.com/spotlights/octopath-traveler-s-hd-2d-art-style-and-story-make-for-a-jrpg-dream-come-true?lang=en-US)。
