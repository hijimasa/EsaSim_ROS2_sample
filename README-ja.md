# EsaSim_ROS2_sample
[English](README.md) | 日本語

## 概要
![目標地点へ走るローバーの、実行後の再生](doc/replay.jpg)

[esasim_ros2_sim](https://github.com/hijimasa/esasim_ros2_sim) のサンプルのワークスペースです。
esasim_ros2_sim は、[EsaSim](https://esacode.com) のフローから ROS 2 のシミュレーションを動かし、ノードの動作を判定します。
このリポジトリには、例を動かすのに必要なものが確認済みの版でそろっていて、ビルドと実行のための Docker イメージが付いています。

例では、[mujoco_ros2_sim](https://github.com/hijimasa/mujoco_ros2_sim) 上でローバーを 5 つのシナリオ
（目標と開始姿勢が違う）で目標地点まで走らせ、シナリオごとの合否、rosbag、3D の再生、動画を出します。

## 必要なもの
- Docker と、ビルド時のネットワーク接続（MuJoCo のリリースなどをダウンロードします）。
  Docker を使わない場合は、Ubuntu 24.04 と ROS 2 Jazzy。
- [EsaSim](https://esacode.com) のアカウントと、ワークスペース、プロジェクト。

## インストール
1. サブモジュールごとクローンします。
```
git clone --recursive https://github.com/hijimasa/EsaSim_ROS2_sample.git
```
クローン済みの場合は `git submodule update --init --recursive` を実行します。

2. Docker イメージをビルドします。
```
cd EsaSim_ROS2_sample/docker
./build-docker-image.bash
```

3. Docker コンテナを起動します（名前は `ros-jazzy-esasim-sample`）。
   このリポジトリの `ros2_ws` が、コンテナの `~/ros2_ws` になります。
```
./run-docker-container.bash
```

4. コンテナの中で ROS 2 パッケージをビルドします。
```
colcon build --packages-up-to esasim_ros2_sim
source install/setup.bash
```

5. ビルドを確かめます。シミュレータを画面なしで起動し、ローバーをスポーンして例の制御を動かし、
   目標に着いたかを表示します。EsaSim は使いません。
```
./scripts/check_example.sh
```
```
spawned rover
driving to (2, 1) ...
the rover is at (1.96, 0.98), 0.05 m from the goal
OK
```

Docker を使わない場合、`ros2_ws` は ROS 2 Jazzy のホストでそのままビルドできます。必要な apt パッケージは
[docker/dockerfile](docker/dockerfile) にあります。`~/ros2_ws` として使うか、ブロックの設定「Setup file」を置いた場所に変えます。

## EsaSim につなぐ
1. **コンテナの中でワーカーを起動する。** EsaSim のダッシュボードの Computing > My computing > Add a machine で、
   ペアリングコードが手に入ります。コンテナの中で次を実行します。
```
./scripts/start_worker.sh <CODE>
```
   初回は、ワーカーのプログラムを `~/esasim` にダウンロードしてペアリングします
   （`~/esasim` はこのリポジトリの `worker/` フォルダなので、コンテナを消しても残ります）。
   そのあと、Ctrl+C で止めるまでワーカーを動かします。2 回目以降はコードなしで起動します。
   ダッシュボードに表示されるインストール用の 1 行は使いません。systemd のサービスを作るもので、コンテナにはサービスがないためです。

2. **ブロックをワークスペースに追加する。** ブロックは `ros2_ws/src/esasim_ros2_sim/blocks/` にあります。
   フォルダ 1 つがブロック 1 つで、定義（`block.json`）とコードが入っています。手順は
   [EsaSim の準備](https://github.com/hijimasa/esasim_ros2_sim/blob/main/README-ja.md#esasim-の準備)を見てください。

3. **ロボットをプロジェクトのアセットに追加する。** `robots/rover.urdf` として置きます。ファイルは
   `ros2_ws/src/mujoco_ros2_sim/mujoco_ros2_sim_tests/test/urdf/rover.urdf` です。

4. **フローを作る。** `ros2_ws/src/esasim_ros2_sim/flows/rover-drive-to-goal.json` から作ります。

手順 2〜4 は、EsaSim の [MCP サーバー](https://esacode.com/docs/mcp)につないだ、このリポジトリを読める AI アシスタントに
任せられます。依頼の例:

> 私の EsaSim のプロジェクトに、ros2_ws/src/esasim_ros2_sim/blocks のブロック（それぞれの block.json とコード）を作り、
> rover.urdf をプロジェクトのアセットに robots/rover.urdf として置き、
> ros2_ws/src/esasim_ros2_sim/flows/rover-drive-to-goal.json のフローを作ってください。

## 使い方
EsaSim からフローを実行します。コンテナの中のワーカーが受け取ります。25 秒のシミュレーション 5 シナリオで、
再生と動画を含めて数分かかります。

| 場所 | 得られるもの |
|---|---|
| Summary、Scenarios | シナリオごとの合否と数値。`far` は不合格です（到着が制限時間の 15 秒を過ぎるため） |
| Time to goal、Paths | 同じ結果のグラフ |
| Replay (3D) | 各シナリオの走行を 3D ビューで再生。合否が付きます |
| Replay (video) | シナリオごとの動画 |
| 結果のファイル | `<シナリオ>.jsonl`（関節状態と姿勢）、シナリオごとの rosbag、`results.csv`、`metrics.json` |

自分のノードを評価するには、そのパッケージを `ros2_ws/src` に置いてビルドし、ROS 2 simulation ブロックの設定「Launch」を
書き換えます。設定、シナリオ、実行の流れは
[esasim_ros2_sim の README](https://github.com/hijimasa/esasim_ros2_sim/blob/main/README-ja.md#自分のノードを評価する)にあります。

## 入っているもの
| パス | 内容 |
|---|---|
| `ros2_ws/src/esasim_ros2_sim` | ブロック、その道具、例のノード（サブモジュール） |
| `ros2_ws/src/mujoco_ros2_sim` | シミュレータ（サブモジュール） |
| `ros2_ws/src/simulation_interfaces` | simulation_interfaces 2.1.0（サブモジュール） |
| `ros2_ws/src/simulation_ros2_utils` | シミュレータが使う（サブモジュール） |
| `ros2_ws/scripts/check_example.sh` | EsaSim なしでビルドを確かめる |
| `ros2_ws/scripts/start_worker.sh` | コンテナの中で EsaSim のワーカーを取得・ペアリング・実行する |
| `docker/` | イメージと、そのビルド・起動のスクリプト |
| `worker/` | EsaSim のワーカーとペアリングの情報（リポジトリには入りません） |

## ライセンス
Apache-2.0。サブモジュールにはそれぞれのライセンスがあります。
