# 角色、朝向與動作

## 先讓一個角色看起來始終是同一個人

建立一張簡短規格表。例子採腳底為原點、水平地面、Y 朝上，每格 48×64，頭頂到接地線 48 個像素，目標身高 1.5 個世界單位。數字依專案換算。

| 項目 | 做法 | 在引擎裡看什麼 |
|---|---|---|
| 身形與辨識 | 鎖定髮型、頭身比、肩寬、手持側、腰包位置，列出正面、斜面、背面應見與應被遮住的細節 | 轉身時背帶有延續，左右手符合設定，頭飾不會憑空消失 |
| 姿勢與腳步 | 採相同畫格與腳底中點。先做接地、交叉、對腳接地、反向交叉，標記承重腳與事件 | 支撐腳的接地高度一致，擺動腳能抬起，身體可有重心起伏 |
| 素材來源 | 用自有參考、授權姿勢卡與角色設定說明做少量驗證。換裝先試最大帽子、最長武器和不對稱配件 | 在原尺寸、遊戲實際縮放、淺色及深色背景看剪裁和輪廓 |
| 圖集 | 每格保留透明空間和邊界。個別裁切過的幀需記原錨點，圖集縮小要有足夠間隔 | 斜視與縮遠時看有無鄰格滲色、細線閃爍或髮邊色塊 |

當 `AnimatedSprite3D.centered = true`，原點放在腳底，所有父節點縮放為 1 時，可先取 `pixel_size = 1.5 / 48`。若以左上角為原點，接地線位於 y=58，`offset.y = 58 - 64/2 = 26`。正的偏移會把圖往上移。向左右翻轉的圖最好共用水平中心，避免換向橫跳。用碰撞體貼地，獨立處理視覺偏移。

## 在 Godot 接上角色

`CharacterBody3D` 管碰撞和世界速度，子節點 `AnimatedSprite3D` 顯示角色，互動或打擊範圍綁世界朝向。可從 `BILLBOARD_FIXED_Y` 開始，保持直立。上方俯視太陡會看扁，改調俯角、測完整 billboard 或另備俯視素材。觀察鞋底是否插入地面。相機俯角與精靈畫出的透視要相容。

1. 在 `SpriteFrames` 建立 `idle_` 和 `walk_` 各向循環。讓同一動作所有方向的接地幀、順序、持續時間一致。檔名不同就明確映射。
2. 正面指角色朝觀眾，右指畫面右側。由畫面下方向右依次編號。鏡像預設關閉，只有確認造型及動作對稱後才開啟。獨立左向圖優先。

| 索引 | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---|---|---|---|---|---|---|---|
| 圖名後綴 | front | front_r | right | back_r | back | back_l | left | front_l |
| 允許鏡射且缺圖時 | — | — | — | — | — | 翻 3 | 翻 2 | 翻 1 |

**只有五向圖，刀永遠握在右手。** 若刀、右手和身體已合成同一張圖，保留五向，補畫左後、左、左前三向，關閉整體鏡射。可拆層時，鏡射對稱身體，武器依角色自身右手的逐方向、逐幀握點定位，指定哪些幀在身前或身後。若用世界空間掛點，水平朝向向量正規化後與世界上方向做外積可取得角色右側。面向觀眾時，角色右手位於畫面左側。測站立轉一圈和拔刀，逐幀看手掌是否貼合刀柄、刀身是否正確遮擋。

3. 將 [hd2d_facing.gd](../assets/hd2d_facing.gd) 放入專案適當位置。這個例子假設路徑為 `res://actors/hd2d_facing.gd`、四個輸入已綁定、走路方向決定面向，並使用遊戲中的主相機。既有移動器只接選圖部分。在角色腳本合併下列邏輯。

```gdscript
const Facing := preload("res://actors/hd2d_facing.gd")
@export var view_camera: Camera3D
@export var speed := 3.2
@export var mirror_ok := false
@onready var art: AnimatedSprite3D = $AnimatedSprite3D
var heading := Vector3.BACK
var sector_id := -1
var walking := false
var missing_clips := {}

func _physics_process(delta: float) -> void:
    var stick := Input.get_vector("move_left", "move_right", "move_up", "move_down")
    var move := Facing.world_input(stick, view_camera.global_basis)
    velocity.x = move.x * speed
    velocity.z = move.z * speed
    if not is_on_floor():
        velocity += get_gravity() * delta
    move_and_slide()
    if move.length_squared() > 0.001:
        heading = move.normalized()
    var actual := get_real_velocity()
    walking = move.length_squared() > 0.001 and Vector2(actual.x, actual.z).length() > 0.05

func _process(_delta: float) -> void:
    sector_id = Facing.sector(heading, view_camera.global_basis, sector_id)
    var action := &"walk" if walking else &"idle"
    if not Facing.play_loop(art, action, sector_id, mirror_ok):
        var key := "%s_%s" % [action, Facing.EIGHT[sector_id]]
        if not missing_clips.has(key):
            missing_clips[key] = true
            push_warning("檢查循環、幀數與缺圖 " + key)
```

範例保留上一個有效動作，每個缺漏只警告一次。下一個有效方向會自動恢復。缺圖包含不存在或零幀的動畫，僅在允許鏡射時才會改取對側。正式驗收前補齊警告對應的資源。使用 `move_and_slide()` 時，水平速度採每秒單位，僅加速度積分需乘時間差。

相機旋轉後仍要換站姿，保存最後的世界朝向。把鏡頭更新排在選圖之前，同畫格使用相同的相機基底。以鏡頭右向量在地面的投影為準，預設在 22.5° 邊界外多留 3° 才換圖，抑制來回跳幀。此法假設相機無翻滾、俯角小於 90° 且以鏡頭方向近似整個畫面的朝向。廣角邊緣或極近鏡位另測視差。戰棋和鎖定敵人時，由規則層給 `heading`，不要用螢幕朝向計算背擊。攻擊或受擊期間暫停循環選圖，交給動作狀態管理。

## 診斷腳滑

用相同鏡位錄一圈走跑，先關閉鏡頭平滑和晃動。逐幀觀察承重腳相對同一塊地磚的位移。若一個完整左右步循環設計移動 1.6 公尺，實速 3.2 公尺／秒，目標為每秒兩循環。等長六幀等於每秒十二幀。依實速調整播放率，站定時切閒置。非等長幀依總時長換算。若角色迎牆還在走，查實際位移。若全景同時跳，先查鏡頭與物理更新時間。聲音跟接地事件和腳下材質，換向時避免同一腳步重播。

參考 [SpriteBase3D](https://docs.godotengine.org/en/stable/classes/class_spritebase3d.html)、[AnimatedSprite3D](https://docs.godotengine.org/en/stable/classes/class_animatedsprite3d.html)、[行走週期比較](https://manningkrull.com/__pixel-art/walking.php)。
