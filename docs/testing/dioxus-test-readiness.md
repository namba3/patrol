# Dioxus UIテスト導入準備状況

調査日: 2026-10-11。リポジトリのコード、Cargo設定、CI、docsを確認した結果です。ここでは準備と判断基準を記録し、`dioxus-test`の導入やUIリファクタリングは行っていません。

## 現状

- `ui/` は独立crate `patrol-ui`、Rust 2024/MSRV 1.89、Dioxus `0.7.10` の `web` featureです。`ui/Cargo.lock`があります。Dioxus Router、SSR、`dioxus-test`は依存にありません。
- `ui/Dioxus.toml` は `default_platform = "web"`、出力先 `../web/dist`、base path `ui`です。`scripts/build_ui.sh`がWebAssembly bundleを作り、root `build.rs`が本体へ埋め込みます。
- 画面は `ui/src/main.rs` の一画面です。構成は上部接続/言語/手動更新、対象数サマリー、検索可能な状態テーブル、通知一覧とフィルター、集計、条件表示する履歴ダイアログです。CSSは `ui/assets/main.css`、Fluent翻訳はja/enのFTLにあります。
- `app`にSignal、HTTP status polling、WebSocket再接続、localStorage設定、CSVダウンロードがあります。外部境界は `/api/v1/status`、`/api/v1/history`、WebSocket、ブラウザーstorage/DOM/時計です。API取得エラーは型 `ApiError`、履歴はローディング/エラー/ページ状態で表現されています。
- `StatusRow`、`EventCard`、`SummaryLine`、`HistoryDialog`、`HistoryEntryView`はProps/Callbackを持ちます。Router遷移、フォーム送信、タブはありません。履歴はダイアログとして表示します。
- UI内の純粋関数候補は `filtered_statuses`、`status_rank`、`safe_http_url`、`history_diff`、CSV生成/エスケープ、時刻表示等です。UI crateに `#[test]`、SSR、VirtualDom、component testはありません。
- rootのRustテストにはドメイン/application/infrastructure/API testが多数あり、MockPoller/Repositoryや一時ファイルを使います。`web.rs`ではAPI handlerのテストがあります。Playwright poller unit testsは存在しますが、UIブラウザーE2Eとは異なります。
- `.github/workflows/ci.yml` はroot crateだけにfmt、Clippy、test、release buildを実行し、`PLAYWRIGHT_SKIP_DRIVER_DOWNLOAD=1`です。UI crate bundle、Chromiumの起動、E2E、visual regressionはCIにありません。
- UIに `data-testid` はありません。言語select、status region、表region、列見出し、一部ボタンのaria-labelはあります。検索入力や履歴ダイアログの意味的識別は強化余地があります。
- リポジトリ内に課題追跡ファイルは見つかりませんでした。この資料末尾の課題表を、今回整備した文書上の初期バックログとします。優先度はP1（重要）、P2（通常）、P3（改善）です。

## バージョンと公式情報

本リポジトリで確認したUI依存バージョンはDioxus 0.7.10です。公式Dioxus 0.7 testing guideはRust unit test、`dioxus-ssr`によるRSX構造比較、Playwright E2Eを説明し、hook testはVirtualDomを手動で駆動する例を載せています。[Testing and Debugging](https://dioxuslabs.com/learn/0.7/guides/testing/)、[Web Testing](https://dioxuslabs.com/learn/0.7/guides/testing/web/)

調査時点の公式 [DioxusLabs/dioxus-test](https://github.com/DioxusLabs/dioxus-test) はREADMEでexperimental libraryと説明し、「More details to come」としています。公開ブランチの `Cargo.toml` は `dioxus-test 0.1.0` としていますが、依存は `dioxus-core/html/native-dom 0.8.0-alpha.1`、開発依存 `dioxus 0.8.0-alpha.0`、Blitz betaです。確認可能な安定リリース、詳細な公開API/互換表は見当たらず、現在の0.7.10 UIとの直接互換性は確認できません。従って本計画では導入不可と断定せず、現時点では **Blocked（互換性と公開APIを検証するPoCの開始条件が未達）** とします。開発版依存や非公開APIを組み込む計画にはしません。

## テスト容易性評価

採点は各軸0〜5点です。0は未分離で再現困難、3は部分的に制御可能または変更が必要、5は独立し決定的に検証できる状態です。中間点はコードから確認できる分離度に基づきます。合計を `各軸の点数合計 / (軸数 × 5) × 100` で正規化し、各画面の平均とします。Ready判定はコンパイル/API互換を含むため、点数だけから自動推定しません。

| 対象 | 独立性 | 状態明確 | 依存分離 | 識別容易 | Fixture再現 | 非同期制御 | 副作用安全 | 決定性 | 合計/40 | 総合 | 実装可能性 | 理由・改善 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- | --- |
| 状態テーブル/StatusRow | 4 | 4 | 3 | 3 | 4 | 4 | 4 | 4 | 30 | 75 | Minor Changes | rowはProps主体、検索/並替は純関数。検索入力にlabel/aria-labelを追加し、filter関数をfixtureで検証。 |
| 全体画面/app・サマリー | 2 | 2 | 1 | 3 | 2 | 1 | 2 | 2 | 15 | 37.5 | Refactoring Required | SignalとAPI、時計、storageが密接。API状態をservice境界へ寄せ、成功/失敗fixtureを導入。 |
| 通知一覧/EventCard | 3 | 3 | 2 | 3 | 3 | 2 | 3 | 3 | 22 | 55 | Minor Changes | EventCardはProps主体だがWebSocket受信はapp内。固定イベントfixtureと接続fakeが必要。 |
| 履歴ダイアログ/HistoryEntryView | 3 | 3 | 2 | 3 | 3 | 2 | 3 | 3 | 22 | 55 | Minor Changes | Propsで表示状態を注入できる。dialog role/label追加、page/error fixtureと遅延応答制御が必要。 |
| フィルター/CSV/差分計算 | 5 | 5 | 5 | 4 | 5 | 5 | 5 | 5 | 39 | 97.5 | Ready | 純粋関数とRust test向き。ただしUI crate自体のtest実行をCIがまだ行わない。 |
| locale切替と保存 | 2 | 3 | 1 | 3 | 2 | 3 | 2 | 3 | 19 | 47.5 | Minor Changes | FTL bundleは分離しているがブラウザーnavigator/localStorage/document依存。locale format unitとbrowser context E2Eを分担。 |

対象6行の平均による全体評価は **61.25/100（約61.3点）** です。画面全体の副作用境界とlocale永続化がcomponent操作試験を難しくしている一方、pure functionとProps中心の表示部品は比較的テストしやすいため、この平均点だけで一律の導入可否は決めません。

### 採点理由（軸ごとの根拠）

各行の軸順は「独立性、状態管理、外部依存分離、識別容易性、fixture再現性、非同期制御、副作用安全性、決定性」です。表の改善案と合わせて、各点の根拠を記します。

- **状態テーブル/StatusRow (4,4,3,3,4,4,4,4):** 表示行はPropsで独立し、status値も明示されfixture化しやすい一方、親からAPI状態が流入します。行と履歴ボタンに意味属性はありますが、検索入力の名前付けと安定した行セレクターがありません。行表示自体に非同期・破壊的副作用はなく、同じPropsで同じ表示になります。
- **全体画面/app・サマリー (2,2,1,3,2,1,2,2):** appにSignalとstatus fetch/WebSocket/storage/clockが集まり、状態と副作用が結び付いています。画面の大枠や一部領域は意味的に識別できますが、各状態を個別注入する入口が弱く、fixtureと非同期順序を制御しにくいです。ファイル削除等の危険な作用はないものの、browser APIと時間に依存して完全決定的ではありません。
- **通知一覧/EventCard (3,3,2,3,3,2,3,3):** EventCardはPropsで描画しイベント型は値で判定します。親のイベントSignalとWebSocket接続が一体で、WS fakeがないため依存分離と非同期制御を減点しました。通知表示はdata fixtureで再現でき、ネットワーク書込はせず、時刻/翻訳値を固定すれば決定的です。
- **履歴dialog/HistoryEntryView (3,3,2,3,3,2,3,3):** Propsでloading/error/pageを渡せ、状態表現は明示的です。ロード/retry/page操作は親のSignalとHTTP async taskに結び付き、dialog role/nameがないため識別と制御に小変更が要ります。履歴表示は読み取り専用でfixtureから再現できます。
- **フィルター/CSV/差分計算 (5,5,5,4,5,5,5,5):** 入力値を受けて値を返す純粋関数群のため独立性、状態・外部依存の分離、fixture性、同期的制御、安全性、再現性を満点としました。アクセシビリティは計算関数ではないため4点。UI crateにテスト実行のCI経路がないことは実装可能性側の留保です。
- **locale切替と保存 (2,3,1,3,2,3,2,3):** Fluent bundleは定義済みですが、選択状態はapp Signalにあり、初期値/保存はnavigator、localStorage、documentに依存します。select自体はaccessible nameを持つものの、保存状態のbrowser context準備が必要です。fixtureでlocale値は再現できますが、永続化を操作し再起動するため独立性・副作用安全性・再現性を減点しました。

8軸のうちUI識別はDOMの意味的アクセシビリティと操作対象をもとに採点しています。ビルド/ブラウザー実行で確認した採点ではなく、ソース静的調査です。Visual層はCSSがありresponsive breakpointも定義されていますが、画面寸法ごとの描画結果は未検証です。

## 制約と未解決事項

1. `dioxus-test`現在の公開Cargo依存はDioxus 0.8 alphaであり、プロジェクトの0.7.10と異なります。API、イベント種別、非同期scheduler、CI runnerのサポートも要検証です。
2. Dioxus 0.7でのcomponent testを独自VirtualDom harnessで実装する場合、公式ガイドの例のように内部schedulerやrender操作へ結合します。小さな必要性が確認できるまで独自基盤は作りません。
3. SSRは構造検証向けで、`web_sys`、storage、WebSocket、CSS layoutの実行を証明しません。UI crateが現在SSR featureを有効にしていないため、feature分離を含む試験が必要です。
4. CIがUI buildを行わないため、UI変更時のWASM compile errorを通常CIで見逃す可能性があります。短いUI build jobを追加する課題を登録します。
5. appのAPI polling intervalはSignalからfuture開始時に取得されるため、再描画だけで既存futureの周期が置換されるか等は現行runtimeで確認が必要です。将来テスト設計時に挙動を勝手に仮定しません。
6. E2EはAPI fixtureが必要です。実際のPatrol巡回を起動するとPlaywright/browserやネットワーク依存が混在するため、UI表示試験は固定応答のローカルfixtureを使います。

## 導入ロードマップ

| Phase | 内容 | 開始条件 | 完了条件 | 依存 |
| --- | --- | --- | --- | --- |
| 1 現行環境のテスト整備 | 純関数・状態計算のRust test、API handler testの再利用、必要に応じSSRとPlaywright | UIの振る舞いを変更する作業がある | 重要な純関数に境界テストがあり、SSRを使うならUI crateでコンパイル可能。E2Eは固定APIに接続 | 既存root test、Dioxus 0.7機能検証 |
| 2 テスト容易性改善 | component boundaries、accessibility labels、fixture/fake、side-effect seam | Phase 1でcomponent操作を安全に検証できない具体例が出る | 同一fixtureで対象表示を再現でき、外部書込なしに非同期成功/失敗を制御 | 必要箇所だけの小規模リファクタリング |
| 3 `dioxus-test`導入可否検証 | Dioxus互換、公開API、操作イベント、async、CI、保守/破壊変更のPoC | 安定版Dioxusとの互換を示す公開コード/リリースがあり、MSRVとライセンスを確認 | 代表componentで再現可能なPoC、Playwrightとの差分、CI成功率/速度を記録し採否決定 | upstreamの成熟とバージョン整合 |
| 4 試験導入 | 小さな操作可能componentを選びPoC拡大 | Phase 3で採用基準を満たし、テストAPIを固定できる | 操作・Props変更・再描画が決定的に実行でき、失敗時に診断できる。E2Eとの重複を整理 | Phase 3承認、CI runner |
| 5 本格導入 | 重要componentへ展開、CI化、継続改善 | Phase 4で安定性と保守コストを複数変更サイクルで確認 | テストがPRで再現可能、flakeと実行時間が予算内、シナリオ一覧と実装が同期 | テスト維持担当、CI時間 |

Phase 3〜5は、`dioxus-test`が安定版Dioxusをサポートすること、必要なイベントと非同期動作が公開APIで可能なこと、MSRV/CIで再現可能なこと、Playwrightより適切なcomponent coverageを追加することを全て満たす場合にのみ進めます。条件を満たさない場合はUnit/SSR/Playwrightの組み合わせを継続します。

## 導入判断基準

- upstreamに利用方法・対応Dioxusバージョン・破壊変更方針が公開され、単なるmain branchの開発依存にとどまらない。
- 安定版0.7 UIとの互換が確認されるか、通常のDioxus更新計画に沿って整合する。導入のためだけのalpha移行はしない。
- button/input/select操作、Props再投入、Signal再描画、イベント待ちを公開APIでテストできる。
- localStorage/HTTP/WSを無理に実ブラウザーへ逃さず、UnitまたはE2Eとの責務分担が明確になる。
- Linux CIで固定バージョンの再現実行ができ、実行時間・失敗率・診断性をPoCで記録できる。
- ライセンス、MSRV、依存ツリー、保守状況を採用時点に確認する。

## 初期課題表

リポジトリに既存の課題表ファイルがないため、以下を文書上の初期バックログとします。完了時は該当行に証跡を追記または別issue番号に移管してください。

| ID | 優先度 | 対象/課題 | 完了条件 |
| --- | --- | --- | --- |
| UIT-01 | P1 | CIが独立 `ui/` crateとWASM bundleを検証しない | Rust 1.89/stableに沿うUI build jobが追加され、PRで成功する |
| UIT-02 | P1 | `dioxus-test`とDioxus 0.7.10の互換性・公開API未確認 | upstreamの対応版とAPIを確認し、PoC結果またはBlocked理由を記録する |
| UIT-03 | P2 | app内にAPI polling/WebSocket/storage副作用が集まる | status/historyとevent受信を外部書込なしのfixtureで個別に再現できる |
| UIT-04 | P2 | 検索入力と履歴dialogのアクセシブルな識別不足 | 検索にlabel/name、dialogにrole/nameがあり、画面内操作対象が意味属性で選べる |
| UIT-05 | P2 | UI crateに純関数の回帰テストがない | filter/sort、CSV式無害化、URL制限、差分境界についてUI crateで実行するtestを追加 |
| UIT-06 | P2 | 非同期成功/失敗/遅延の固定fixtureがない | APIとWebSocket fakeでloading/success/error/reconnectをsleepなしに再現できる |
| UIT-07 | P3 | UI操作とresponsive layoutのE2E/visual証跡がCIにない | 優先シナリオとviewportを固定したブラウザーjobまたは明示的な手動手順がある |
| UIT-08 | P3 | 重要画面の空/大量データ・locale境界が未整理 | シナリオ一覧のP1/P2をfixtureと方式に結び付け、実装状況を更新する |
