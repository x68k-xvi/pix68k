<# :
@echo off
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -Command "iex ((gc '%~f0' -Raw -Encoding UTF8))"
pause
exit /b
#>

# 実行ファイルのフルパス
$exe = 'C:\workspace\pix68k\build\pix68k.exe'

# 追加オプション($optsを上書きできます)
$ext = @(

    '-0',   'disk/1.xdf'
    '-1',   'disk/2.xdf'

)

# オプション設定「#」以降はコメント
$opts = @(

    # メディア関連
#   '--write-back' # ディスクに書き込まれていたら、終了時にイメージのファイルを書き換える
#   '--read-only'  # ディスクを書き込み禁止にする

    # FDD
#   '-0',     'disk/fd0.xdf' # FDD0 フロッピーディスクのイメージ(XDF/DIM/D88)。既定ではファイルに書き戻さない
#   '-1',     'disk/fd1.xdf' # FDD1 同上

    # SASI
#   '-h', 'hdd/hdd0.hdf' # SASI のハードディスクのイメージ を ID 0 につなぐ

    # SCSI
#   '--sc', '0', 'scsi/SYSTEM.HDS' # SCSI のハードディスクのイメージをSCSI ID(0-6)につなぐ。

    # CD-ROM
#   '--cd',    'cd/cd.iso' # CD-ROMのイメージ(ISO または CUEと、そこに書かれた BIN/WAV)をSCSIのCD-ROM装置としてつなぐ
#   '--cd-id', '6'         # CD-ROMを接続するSCSI ID(既定は6)

    # WINDRV
#   '--windrv',  'windrv'   # ホストのフォルダをHuman68kのドライブとして見せる(CONFIG.SYSにDEVICE=WindrvXM.SYSが必要)
#   '--windrv-readonly'     # --windrv のドライブを読み出しだけにする
#   '--no-windrv-readonly'  # --windrv のドライブを書き込み可能に戻す

    # FUK
#   '--fuk',      'on'           # FUK(USBでつなぐ実物のFDCとFDD)を内蔵のFDCの代わりに使う。on か PORT_A,PORT_B。使っている間は -0 / -1 のイメージを使わず、ステートは保存できない
#   '--fuk-lead', '0'            # FUK の DMA の Read のデータを渡し始めるまでの遅れ(マイクロ秒、0-200000)。0 は自動
#   '--fuk-read', '0', 'fd0.xdf' # FUK のドライブ N(0-3)のディスク(2HD)を XDF のイメージに読み出して終わる。X68000 は動かさない。--fuk も要る。FILE があれば上書きしない

    # ROM系
    '-r',             'rom'                 # IPLROM.DAT と CGROM.DAT の場所
#   '--ipl',          'rom/IPLROM.DAT'      # IPL ROM のファイル

    # SRAM系
    '--sram',         'sram.dat'    # SRAMの保存先。起動時に読み、書き換えられていたら終了時に書く
#   '--sram-dir',     'sram'        # SRAMの保存先のフォルダ(先に作っておく)。ファイル名はCPUごとに sram.dat / sram30.dat / sram060.dat。--sram の指定があればそちらが優先なので、使うときは --sram の行を無効にする
#   '--no-sram'                     # SRAMのファイルを読み書きしない
#   '--boot-warn'                   # SRAMからの起動と、FD のブートセクタの書き換えを知らせる(既定)。設定ファイルの boot_warn=off を打ち消す
#   '--no-boot-warn'                # SRAMからの起動と、FD のブートセクタの書き換えを知らせない
    '--sram-memsize', 'fix'         # fix(既定)なら起動のたびに、SRAMに書かれたメインメモリの容量をエミュレータの容量(--ram、既定 4MB)に書き換える。keepならSRAMの値をそのまま使う
#   '--sram-boot',    'std'         # SRAMの起動装置を書き換える。std、hd0-hd15、scsi0-scsi6、2hd0-2hd3、rom$XXXXXX、ram$XXXXXX、keep が指定可能。SRAM のファイルにも保存される

    # 設定ファイル
#   '--config',       'pix68k.cfg'  # configファイルの読み込み
#   '--profile',      'NAME'        # 起動の組み合わせ --config のディレクトリの pix68k-NAME.cfg を、--config のファイルの共通の項目に重ねて読む。メニューの「Save settings」は、共通の項目を --config に、そのほかを pix68k-NAME.cfg に書く

    # ディレクトリ
    '--image-dir',    'disk'           # メニューでディスクのイメージを選ぶディレクトリ
    '--state-dir',    'state'          # ステートのファイルの場所

    # 機種設定
    '--cpu',   '68000'              # MPU68000
    '--clock', '16'                 # 10 or 16 or 24
#   '--cpu',   '68030'              # MPU68030 IPL ROMはIPLROM30.DAT/SRAMはsram30.datを使用する
#   '--clock', '25'                 # 25 で固定
#   '--cpu',   '68060'              # MPU68060 IPL ROMはIPLROM060.DAT/SRAMはsram060.datを使用する。ROM30_060.DATがあれば使用する
#   '--clock', '100'                # 68060は25～196MHzまで指定可能(既定50。実機の060turboは50)。本体のバス(25MHz)の時間は変わらない
#   '--cpu32-core',  'yac68k'       # 68030/68060のCPUコア。prev(既定)か yac68k。yac68kで保存したステートは prev では読めない
#   '--cpu060-wait', 'estimate'     # --cpu32-core yac68k の68060のバスの時間。estimate(既定)、none、nsの値7つを , で区切ったもの(docs/yac68k-cpu32.md)

    # 速度追加設定
#   '--max-speed'               # CPU(68000/68030/68060)の命令を、実時間に間に合う範囲で一番速く動かす
#   '--speed060',        '6400' # 古い書き方。060turbo のクロックを --clock × N / 100 (MHz。四捨五入して 25 から 196)に読み替える。5 から 6400、既定 100。--clock を使うこと
#   '--max-speed-limit', '0'    # 060turbo で、--max-speed が上げる速さの上限。既定の 0 は上限なし。100 で実機の速さまで
#   '--no-wait'                 # 実時間に合わせず、できるだけ速く動かす(音も出力されません)

    # メモリ設定
    '--ram',       '12MB'  # 本体メモリ(1-12MB)
    '--high-mem',  '16MB'  # X68030のハイメモリ($01000000から、最大16MB)
    '--local-mem', '256MB' # 060turboのローカルメモリ($10000000から、最大256MB、既定128MB)

    # スプライト設定
    '--bus-sync-sprite'       # X68030と060turboで、スプライトの読み書きも、I/Oと同じ1.6マイクロ秒ごとの区切りにそろえる。既定はそろえない。
    '--sprite-ram',     '64k' # スプライトのメモリの量。32k or 64k

    # FC2pin
    '--fc2-cut'               # FC2 ピンをカットした本体にする。NetBSD/x68kのXサーバを動かすときの改造で、ユーザプロセスがスーパーバイザ専用のI/Oをmmapして直接使うOSでは要る
#   '--internal-scsi', 'auto'                 # 内蔵SCSIのある機種か。auto(既定。IPL ROMで見分ける)、on、off。内蔵SCSIのROMがないときの$FC0000〜$FDFFFFの見え方が変わる

    # SCSI
    '--scsi-ex'                          # 外付け SCSI ボード(CZ-6BS1相当)をつなぐ
#   '--no-scsi-ex'                       # 外付け SCSI ボードをつながない。設定ファイルのscsi_ex=onを打ち消す
#   '--scsi-ex-rom', 'rom/SCSIEXROM.DAT' # 外付けSCSIボードのROMファイル。指定すると--scsi-exも付けたことになる

    # FPU
    '--fpu-board'      # 数値演算プロセッサボード(CZ-6BP1相当、MC68881)をつなぐ
#   '--fpu-board', '2' # 2を指定すると2枚目もつなぐ(1なら1枚。--fpu-boardだけと同じ)
#   '--no-fpu-board'   # 数値演算プロセッサボードをつながない。設定ファイルのfpu_board=onを打ち消す
#   '--fpu'            # X68030に68882をつなぐ(既定)。設定ファイルの fpu030=off を打ち消す
#   '--no-fpu'         # X68030から68882を外す

    # RTC
#   '--time', '0'      #RTCの時刻を、地方時の1970-01-01 00:00:00からN秒の時刻から始める(ホストの時間帯は見ない。1700000000 はどこでも 2023-11-14 22:13:20)

    # SOUND
#   '--no-audio'            # 音を出さない
#   '--wav', 'sound.wav'    # 音を出す代わりに、48kHzのWAVに書く
#   '--vol', 'master=0'     # 音量 NAME=dB。NAMEは opm、adpcm、mercury、ymf288、midi、cd、master(全体)。dBは -40 から 12 の整数か off(既定0)。何度でも書ける
#   '--vol', 'midi=-6'

#   '--mercury'                         # まーきゅりーゆにっとをつなぐ
#   '--no-mercury'                      # まーきゅりーゆにっとを外す
#   '--mercury-rhythm', 'rom/mercury'   # YMF288 のリズム音源の音を置いたディレクトリ

    # MIDI
#   '--midi'                                  # MIDI ボード CZ-6BM1(YM3802、$EAFA00、IRQ4)をつなぐ
#   '--no-midi'                               # MIDI ボードを外す
#   '--midi-out',         'sf2'               # MIDIの音源。sf2(既定。--midi-sf2のSoundFont)、mt32、sc55、host(ホストOSのMIDI出力デバイス)、uart(ベアメタル版向け。--midi-dumpのファイルに書く)、none(捨てる)
#   '--midi-sf2',         'sf2/GM.sf2'        # MIDIボードが送ったMIDIを、このSoundFont(SF2)で鳴らして音に混ぜる。--midiも付けたことになる。指定しなければ、送ったMIDIは捨てる
#   '--midi-voices',      '48'                # SoundFontの音源の同時に鳴らすボイスの数(4-256、既定48)
#   '--midi-mt32-ctrl',   'rom/mt32/CM32L_CONTROL.ROM' # MT-32 / CM-32L の CONTROL の ROM。--midi と --midi-out mt32 も付けたことになる
#   '--midi-mt32-pcm',    'rom/mt32/CM32L_PCM.ROM'     # MT-32 / CM-32L の PCM の ROM。--midi と --midi-out mt32 も付けたことになる
#   '--midi-sc55',        'rom/sc55'          # SC-55mkII の 5 つの ROM を置いたディレクトリ。--midi と --midi-out sc55 も付けたことになる
#   '--midi-host-port',   'list'              # --midi-out host の出力デバイス。list は一覧を出して終わる。N は一覧の番号、NAME は名前の一部。--midi と --midi-out host も付けたことになる
#   '--midi-uart-family', 'gs'                # --midi-out uart の先の音源。gs or mt32。止めるバイトが変わる
#   '--midi-delay',       '0'                 # Linux の --midi-out host で、MIDIをそのフレームが鳴る時刻より何ms遅らせるか(0-500、既定0)。Windowsでは効かない
#   '--midi-dump',        'midi.bin'         # MIDIのバイト列をファイルに書く(試験用)

    # ネットワーク(Neptune-X)
#   '--neptune'                               # ネットワークボード Neptune-X(NE2000互換、$ECE000)をつなぐ
#   '--no-neptune'                            # Neptune-X を外す
#   '--neptune-link', 'echo'                  # フレームの送受信の先。echo(既定)、loopback、pcap:IF、tap:NAME、nat(準備なしで外へ接続できる)。--neptuneも付けたことになる
#   '--neptune-mac',  '02:68:6b:00:00:01'     # ボードの MAC アドレス(既定 02:68:6b:00:00:01)

    # RS-232C
#   '--rs232c', 'tcp:9000'                    # RS-232C(SCCのチャネルA)の相手。tcp:PORT で 127.0.0.1 の PORT に待ち受け、tcp:ADDR:PORT で ADDR に待ち受ける。off(既定)はつながない

    # 立体視端子
#   '--stereo', 'sbs'                         # 立体視端子(3Dスコープ)を使うソフトの絵の出し方。off(既定) or sbs(左右の目の絵を左右に並べて出す)
#   '--stereo-swap'                           # 左右の目を入れ替える
#   '--no-stereo-swap'                        # 左右の目を入れ替えない

    # TS-6BGA
#   '--ts6bga', '1'                           # TS-6BGA互換のグラフィックボードのVRAMの窓を$EE0000(1)か$EF0000(2)に置く。0(既定)はつながない。画面はウィンドウに出ない
#   '--ts6bga-screenshot', 'ts6bga.ppm'       # 終了時のTS-6BGAのVRAMをPPMで書き出す。--ts6bga 1 か 2 も要る

    # 画面
#   '--window-size',   '768x512'              # 起動時のウィンドウの大きさ(320x240 から 7680x4320。既定は 768x512)
#   '--fullscreen'                            # 枠なしのフルスクリーンで起動する。実行中は Alt+Enter で切り替える
#   '--video-scale',   'aspect'               # 拡大の仕方。off(1倍)、integer(整数倍)、aspect(4:3で高さいっぱい。既定)、full(画面全体)
#   '--video-filter',  'scanline,mask'        # ブラウン管のように見せる効果。none か scanline、curve、mask を , で並べる
#   '--video-filter',  'arcade_crt'           # アーケードのモニタのように見せる効果(AVX2のあるCPUだけ)。scanline などとは並べず、単独で指定する
#   '--arcade-crt-glow', 'normal'             # --video-filter arcade_crt の、明るい所のまわりに広がる光の強さ。normal(既定) or strong
#   '--scale-up',      'sharp'                # 拡大して出すときの補間。nearest(最近傍)、linear(バイリニア)、sharp(最近傍で整数倍に広げてからバイリニア。既定)
#   '--scale-down',    'area'                 # 縮小して出すときの補間。nearest、linear、area(CPUの面積平均。既定)
#   '--osd',           'on'                   # 画面の右上に fps などを出す。on(既定。余白に入るときだけ)、fps(入らなければ画面に重ねる)、off
#   '--message',       'Hello'                # ウィンドウの左上に文字(UTF-8、\n は改行)を重ねて出す。1行は半角10桁、4行まで
#   '--message-sec',   '10'                   # --message が消えるまでの秒数(既定10。0なら出したまま)

    # 入力
#   '--joy-keys'                              # カーソルキーと Z / X をジョイスティック1(上下左右とトリガA/B)にする。これらのキーは X68000 のキーボードには送らない(既定では送る)
#   '--cursor-numpad'                         # カーソルキーを、テンキーの 8 / 2 / 4 / 6(上 / 下 / 左 / 右)として送る(既定は送らない)
#   '--no-cursor-numpad'                      # カーソルキーをテンキーにしない
#   '--joy1', 'cyber'                         # ジョイスティックのポート1につなぐもの。digital(既定) or cyber(サイバースティックのアナログモード)
#   '--joy2', 'digital'                       # 同上(ポート2)
#   '--joy-menu-ok', 'cross'                  # ソニーのゲームパッドの、F12メニューの決定ボタン。circle(既定。○が決定) or cross(×が決定。PS5と同じ)
#   '--cyber-swap'                            # サイバースティックにしたポートで、左スティックをスティック、右スティックの上下をスロットルにする(既定は右スティックがスティック)
#   '--cyber-invert-y'                        # サイバースティックにしたポートで、スティックの上下を反転する
#   '--cyber-usb-deadzone', '12'              # USB の CYBER STICK のスティックの遊び(0-50 %、既定12)
#   '--cyber-debug'                           # サイバースティックの軸の値を標準エラーに出す

    # 起動後に自動で打つ文字
#   '--type',       'DIR\n'                   # 起動して --type-after フレームたったら、キーボードから打つ(\n は改行)
#   '--type-after', '900'                     # --type を打ち始めるまでのフレーム数(既定900)

    # 試験・診断用
#   '--screenshot',   'screen.ppm'            # 終了時の画面を PPM で書き出す
#   '--dump-text'                             # 終了時のテキスト画面を、読めた半角の字で書き出す
#   '--cpu-diagnostics'                       # 終了時に CPU の状態を JSON で標準出力に出す(読み取りだけ)
#   '--test-pattern'                          # X68000 を動かさず、M0 のテストパターンを出す(キーを押すと色が変わる)
#   '--message-dump', 'message.ppm'           # --message の字の絵(1倍)を PPM で書き出す
#   '--press',        'menu,down,enter'       # --press-after 回(既定60)回ってから、キーを2回に1つずつ押して離す。shift+ を前に付けると左 Shift を押しながら
#   '--press-after',  '60'                    # --press を始めるまでの回数
#   '--pad-press',    '20:back,60:back+start,70:-' # 試験用。仮想のゲームパッドをつなぎ、「回:ボタン」のとおりに押す
#   '--hold-key',     'e3:100'                # N 回めから、usage が U(16進)のキーを押したままにする。U:N。e3 は OPT.1
#   '--cyber-test',   '1:128,128,128,0'       # サイバースティックにしたポートの軸(0-255)とボタン(16進)をこの値に固定する。P:Y,X,T,B

    # CI用
#   '--frames', '120'                         # X68000 の N フレーム分動かしたら終わる。SDL_VIDEODRIVER=dummy と組み合わせる
)
& $exe @opts @ext
