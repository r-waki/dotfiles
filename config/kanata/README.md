# Kanata JIS キーボード設定

[kanata-jis.kbd](./kanata-jis.kbd) は、コンパクトな JIS 配列をベースに、ホームポジションの長押しや同時押しで操作レイヤーを切り替える Kanata 設定です。設定ファイルを正として、この README では各レイヤーの動作を説明します。

## 配置後の起動

dotfiles を配置した後、リポジトリのルートで次のコマンドを実行します。

### Windows (PowerShell)

Scoop で導入した Kanata を起動します。管理者権限の PowerShell が必要です。

```powershell
kanata --cfg "$HOME\dotfiles\config\kanata\kanata-jis.kbd"
```

### macOS

先に Karabiner-Elements を起動してから、リポジトリに含まれる Apple Silicon 用 Kanata を起動します。

```bash
open -a "Karabiner-Elements"
sudo "$HOME/dotfiles/config/kanata/kanata_macos_arm64" --cfg "$HOME/dotfiles/config/kanata/kanata-jis.kbd"
```

初回起動時は、Karabiner-Elements と Kanata に求められる入力監視・アクセシビリティ権限を許可してください。

## 基本動作

- `defsrc` は、物理キーボード上のキーを定義しています。テンキーとナビゲーションクラスターは含みません。
- Windows では、最上段左端の JIS キーを `grv` として定義しています。
- `_` は、そのレイヤーでキーを変更せず、通常のキー入力を引き継ぐ指定です。
- タップ・ホールド判定では、短く押すと通常のキー入力、長押しするとレイヤー切り替えなどの動作になります。
- `concurrent-tap-hold yes` により、複数の tap-hold キーを続けて押した場合も、後から押したキーの判定を並行して開始します。

## ベースレイヤーからの切り替え

| キー | タップ | 長押し |
| --- | --- | --- |
| `a` / `;` | 通常のキー入力 | `num` |
| `s` / `l` | 通常のキー入力 | `cmd1` |
| `d` / `k` | 通常のキー入力 | `ctrl-cmd` |
| `f` / `j` | 通常のキー入力 | `symbols` |
| `v` / `n` | 通常のキー入力 | 左 Alt を押しながら `win-switch` |
| `Space` | Space | `mouse` |
| `無変換` / `変換` | 無変換 / 変換 | `shift_cmd` |

`s` と `d`、または `k` と `l` の同時押しで `ctrl-shift-cmd` に切り替わります。各レイヤーは押している間だけ有効です。

タップ時間と通常のホールド時間はそれぞれ 200 ms です。Space も短く押すと Space、長押しすると `mouse` レイヤーになります。設定ファイルでは 300 ms の `hold-time-slow` も定義されていますが、現在の割り当てでは使用していません。同時押しの判定時間は 50 ms です。

## レイヤー別の割り当て

記載のないキーは通常のキー入力を引き継ぎます。修飾キーを含む割り当ては、Ctrl、Shift、Alt を組み合わせて出力します。

### `base` — 通常入力

通常の JIS 配列で入力します。上記のキーを長押し、または同時押しすると各レイヤーに切り替わります。Caps Lock、左 Ctrl などは、このレイヤーでは別のキーに置き換えていません。

`/` はタップで `/`、ホールドで右 Shift (`RShift`) になります。

### `cmd1` — 移動・ウィンドウ操作

| キー | 動作 |
| --- | --- |
| `q` | Shift + Tab |
| `w` | Tab |
| `e` | Esc |
| `r` / `t` | Home / End |
| `y` | F2 |
| `u` | Page Up |
| `o` | Backspace |
| `p` | Delete |
| `d` | Page Down |
| `h` / `j` / `k` / `l` | 左 / 下 / 上 / 右矢印 |
| `;` | Enter |
| `z` / `x` / `c` | Ctrl + F4 / Alt + F4 / Alt + 下矢印 |

### `ctrl-cmd` — 編集・移動

| キー | 動作 |
| --- | --- |
| `q` / `w` / `e` | Shift + Tab / Tab / Esc |
| `r` / `t` | Ctrl + Home / End |
| `y` | Ctrl + Y |
| `u` | Ctrl + Page Up |
| `i` | Ctrl + Shift + L |
| `o` / `p` | Backspace / Delete |
| `a` | Ctrl + A |
| `s` | Ctrl + S |
| `d` | Ctrl + Page Down |
| `f` | Ctrl + F |
| `h` / `j` / `k` / `l` | Ctrl + 左 / 下 / 上 / 右矢印 |
| `;` | Ctrl + Enter |
| `z` / `x` / `c` / `v` | Ctrl + Z / X / C / V |
| `n` | Ctrl + N |
| `,` / `.` | Ctrl + `+` / `-` |

### `ctrl-shift-cmd` — 選択範囲の移動

| キー | 動作 |
| --- | --- |
| `q` / `w` / `e` | Shift + Tab / Tab / Esc |
| `r` / `t` | Ctrl + Shift + Home / End |
| `u` | Ctrl + Shift + Page Up |
| `d` | Ctrl + Shift + Page Down |
| `h` / `j` / `k` / `l` | Ctrl + Shift + 左 / 下 / 上 / 右矢印 |
| `;` | Enter |

### `shift_cmd` — Shift付き操作

| キー | 動作 |
| --- | --- |
| `q` / `w` / `e` | Shift + Tab / Tab / Esc |
| `r` / `t` | Shift + Home / End |
| `u` | Shift + Page Up |
| `o` / `p` | Backspace / Delete |
| `d` | Shift + Page Down |
| `h` / `j` / `k` / `l` | Shift + 左 / 下 / 上 / 右矢印 |
| `;` | Enter |

### `num` — 数字・ファンクションキー

| キー | 出力 |
| --- | --- |
| `q` / `w` / `e` | F9 / F8 / F7 |
| `a` / `s` / `d` | F6 / F5 / F4 |
| `z` / `x` / `c` | F3 / F2 / F1 |
| `u` / `i` / `o` | 7 / 8 / 9 |
| `j` / `k` / `l` | 4 / 5 / 6 |
| `n` / `m` / `,` / `.` | 0 / 1 / 2 / 3 |

### `win-switch` — ウィンドウ切り替え

`v` または `n` を長押しすると、左 Alt を押しながらこのレイヤーが有効になります。

| キー | 動作 |
| --- | --- |
| `s` / `d` | Tab / Shift + Tab |
| `u` / `i` / `o` | 7 / 8 / 9 |
| `j` / `k` / `l` | 4 / 5 / 6 |
| `n` / `m` / `,` / `.` | 0 / 1 / 2 / 3 |

### `symbols` — 記号入力

`f` または `j` を長押ししている間に使います。出力アクションは Kanata のキー名で記載しています。`_` は通常入力をそのまま通します。

| キー | 出力アクション |
| --- | --- |
| `7` / `8` | `rbrc` / `bksl` |
| `q` / `w` / `e` | `S-lbrc` / `S-comm` / `S-.` |
| `r` / `t` / `y` / `u` | `-` / `S-yen` / `S-4` / `S-lbrc` |
| `i` / `o` / `p` | `S-rbrc` / `S-bksl` / Delete |
| `[` | `lbrc` |
| `a` / `s` / `d` / `f` | `S-1` / `S-apo` / `/` / `S--` |
| `g` / `h` / `j` / `k` / `l` | `S-6` / `S-3` / `S-8` / `S-9` / `S-2` |
| `;` / `apo` | `S-7` / `apo` |
| `z` / `x` / `v` / `b` | `S-=` / `S-scln` / `S-/` / `S-5` |
| `c` | `S-ro`（JIS配列でアンダーバー `_` を入力） |
| `n` / `m` | `lbrc` / `apo` |

### `mouse` — マウス操作

Space を長押ししている間に使います。移動キーは押している間、マウスポインターを動かします。

| キー | 動作 |
| --- | --- |
| `u` / `i` / `o` | 左上 / 上 / 右上へ移動 |
| `j` / `k` / `l` | 左 / 下 / 右へ移動 |
| `m` / `.` | 左下 / 右下へ移動 |
| `,` | 左クリック |
| `n` | 右クリック |

![keymap](./my_keymap.svg)

## keymap-drawerでの可視化

[変換スクリプト](scripts/kanata_to_qmk.py)は、このリポジトリの `defsrc` に対応した79キーのJIS配列を対象に、標準ライブラリのみで次のファイルを生成します。次のコマンドはリポジトリのルートから実行してください。

```sh
python3 config/kanata/scripts/kanata_to_qmk.py
```

- [kanata-keymap.json](./kanata-keymap.json): QMK形式のレイヤー定義
- [kanata-layout.json](./kanata-layout.json): JIS物理配列の位置・幅を示すQMK形式のレイアウト定義
- [kanata-combos.yaml](./kanata-combos.yaml): 同時押しを図に追加するためのYAML断片

Kanata設定を変更したら、同じコマンドで3ファイルを再生成してください。入力ファイルと出力先を変えたい場合は、`python3 config/kanata/scripts/kanata_to_qmk.py --help` を参照してください。対応していないキーやアクション、想定外の `defsrc` はエラーになります。

### サイトでの表示

1. [keymap-drawer](https://keymap-drawer.streamlit.app/) を開き、右側の「Layout override」で `kanata-layout.json` を読み込みます。
2. 左側の「Parse from QMK keymap」で `kanata-keymap.json` を読み込み、「Parse!」を押します。
3. 同時押しも表示する場合は、`kanata-combos.yaml` の内容を左側のKeymap YAMLの末尾に貼り付けます。

サイトではレイヤー名が `L0`、`L1` のように表示されます。番号と元のレイヤー名の対応は、スクリプト実行時の `Layer names` を参照してください。無変換・変換・かな・ろ・円キーはそれぞれ `INT5`・`INT4`・`INT2`・`INT1`・`INT3` と表示されます。

### 表示上の制約

- 生成したキーマップは**可視化用**であり、QMKファームウェアのビルドやKanata設定の代替には使えません。マウス移動には図示用の独自ラベルを使っています。
- 長押しはQMKの `LT` で近似します。判定時間や判定方式、`v` / `n` 長押し時に同時に押されるAltは図に反映されません。
- 同時押しは別のYAML断片として表します。判定時間やキーを離す順序は図に反映されず、レイヤーの重なり方によっては有効条件も実際と異なる場合があります。
- 物理配列の位置・キー幅は概略です。EnterキーのL字形状など、実機の形状を厳密には再現していません。また記号はOSのJIS配列に依存するため、図はキーコードと修飾キーを表示します。
