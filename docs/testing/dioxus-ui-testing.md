# Dioxus UIテスト設計

この資料はPatrolのWeb UIを変更するときのテスト責務と将来の実装方針を定めます。現在のテスト資産と準備状況は[導入準備状況](dioxus-test-readiness.md)、具体的なケースは[UIテストシナリオ](ui-test-scenarios.md)を参照してください。

## 現在のUI境界

UIは独立した `ui/` crateで、Rust 2024、Rust 1.89、Dioxus 0.7.10のWeb featureを使ってWebAssemblyへビルドします。`ui/src/main.rs` の `app` が単一画面を構成し、status APIとWebSocketから状態を取得します。Dioxus Routerはなく、履歴ダイアログは同じ画面上で条件表示されます。`ui/assets/main.css` がダークテーマとレスポンシブレイアウトを管理し、`ui/locales/ja.ftl` と `en.ftl` が翻訳を管理します。

`StatusRow`、`EventCard`、`SummaryLine`、`HistoryDialog`、`HistoryEntryView`はPropsとEventHandlerを受けるコンポーネントです。状態Signal、HTTP/WebSocket接続、ブラウザーlocalStorage、現在時刻、CSVダウンロードは主に `app` と周辺関数内にあります。フィルター・ソート (`filtered_statuses`)、履歴の差分、CSVエスケープ、URL判定は通常のRust関数として扱えます。

## テスト階層と責務

| 階層 | 責務・対象 | 検証すること | 検証しないこと | 方式・外部依存 | CI方針 |
| --- | --- | --- | --- | --- | --- |
| Unit | ドメイン、変換、状態計算 | 入力と出力、境界値、エラー分類 | DOM、CSS、ブラウザー挙動 | `cargo test`。時刻・乱数を注入または固定 | 現行root CIで継続 |
| Render | RSX/HTML構造、翻訳カタログ | 要素構造、意味属性、空/エラー状態の出力 | 実イベント、レイアウト、ブラウザーAPI | 将来 `dioxus-ssr`。UI crateのビルド可否とfeatureを先に確認 | 導入後にUI crate用jobを追加 |
| Component | 単体コンポーネント操作と再描画 | 操作、Props変更、Signal連動、分岐表示 | 実HTTP、OS統合、CSSピクセル精度 | 成熟・互換性確認後の `dioxus-test`。Fake/Fixtureを渡す | 安定後はPR必須。時間と不安定性を測る |
| Integration | UIとApplication/API契約 | DTO、成功/失敗、状態連携 | 実サービスの副作用 | RustのHTTP handlerテスト、Mock repository/service | root CIの決定的テストに置く |
| Web E2E | ブラウザー上の主要フロー | API接続、locale保存、CSV、ダイアログ操作 | 実対象サイト巡回や本番ネットワークの信頼性 | Playwright、ローカルfixtureサーバー | 専用jobまたは手動。環境と所要時間を明示 |
| Visual | CSSと画面サイズの外観 | 代表的な幅での崩れ、テーマ差 | データ整合性や全ブラウザー互換性 | Playwright screenshot。固定データ・viewport・フォント | 初期は手動/専用job、差分承認を記録 |
| Desktop E2E | 将来ネイティブ化した場合のOS統合 | OSダイアログ、ネイティブ機能 | 現在のWeb UI | 現在対象外。採用platformとrunnerを別途決定 | Desktop renderer導入時に判断 |

`dioxus-test`はComponent階層を補完する候補で、Unit、Render、Integration、Web E2Eの全面的な代替ではありません。Dioxus公式0.7ガイドはRSX比較に `dioxus-ssr`、ブラウザーE2EにPlaywrightを示し、フックについてはVirtualDomを手動で駆動する方法を例示しています。現行CIのroot `cargo test` はUI crateをworkspace memberとして扱わず、Playwright実ブラウザーも起動しません。

## コンポーネント設計

- 表示コンポーネントは表示データをPropsで受け取り、ユーザー操作は型付きCallback/EventHandlerで親へ返します。
- フィルター、ソート、CSV、差分など副作用のない計算はUIイベントハンドラーから通常関数へ分離します。既存の関数を無理に抽象化せず、ロジック変更時にUnitテストを追加します。
- APIアクセス、WebSocket、localStorage、ダウンロード、時計を一つの巨大なテスト用trait群へ早期にまとめません。複数ケースで置換が必要になった境界から小さな関数やserviceへ分けます。
- `app` は画面の状態と副作用を所有します。コンポーネント内部に隠れたグローバル状態やネットワークアクセスを増やさず、同じPropsから状態を再現可能にします。
- Props更新後に表示が変わることを検証し、Hook順序、内部Signal数、CSS classの細部だけを契約にしません。
- 非同期処理は成功・失敗・遅延をFakeで明示し、sleepによるタイミング競争を避けます。現在時刻は固定値にできる境界を使い、テスト間でstorageとSignalを共有しません。

## UI識別とアクセシビリティ

セレクターの優先順位は、アクセシブルネーム付きRole、labelとフォーム値、見出し/region、安定した可視テキスト、最後に必要な `data-testid` です。テスト専用IDを一律に追加しません。

`data-testid` が必要な場合は小文字ドット区切りで領域と操作を表し、翻訳文字列やCSS classに結びつけません。例: `targets.search`, `targets.status-filter`, `targets.row.<stable-id>`, `history.dialog`, `history.next-page`。繰り返し要素は安定したデータIDを末尾にし、時刻や配列indexを使いません。再利用コンポーネントに固定IDを埋めず、呼び出し元から安定IDを渡します。一意性は画面内で保証します。

現在は言語select、接続状態の `role=status`、表region、列見出し、履歴ボタンのaria-labelなどがあります。一方、検索input、履歴ダイアログのdialog semantics、通知領域の操作可能性は確認・改善候補です。テスト用IDを追加する前に、操作要素へlabel/role/accessible nameを付ける方を優先します。翻訳切替テストは翻訳結果を検証し、セレクターは翻訳で変化しない意味的属性を使います。

## Fixture、Fake、Mock

- 状態一覧は `DocStatus` の明示的な値から構成し、正常・失敗・未確認、空、複数件、同一ソートキー、Unicode ID/URLを含むfixtureを用意します。
- `DocUpdateInfo`、`HistoryPage`、`ChangeHistoryEntry` は更新/失敗/復旧、空ページ、ページ境界、切り詰め本文、APIエラーをケース単位で組み立てます。必要になった段階で小さなfixture builderを導入します。
- HTTPはローカルの固定応答またはFake service、WebSocketは明示的に送信・終了するfake streamを使います。外部インターネットをテスト前提にしません。
- localStorageは空/既知値/不正値を独立したbrowser contextで再現します。時刻は固定し、タイマーは制御可能な待機で扱います。
- テストデータは一時ディレクトリまたはメモリー上に隔離します。巡回対象の実ファイル削除、OS設定変更、外部サービス書き込みを行いません。
- `dioxus-test`で非同期やDOMイベントを扱えるかが未確認のため、PoCまではその機能をAPI契約として仮定しません。

## 命名、実行、CI

Rustテスト名は `対象_条件_期待結果`（例: `filtered_statuses_search_is_case_insensitive`）とし、Playwrightは利用者の操作を含む短い英文で書きます。各テストは一つの振る舞いを検証します。

現行の開発コマンドはrootの `cargo test` と `cargo fmt --check` です。UI source、locale、CSSの変更後は `./scripts/build_ui.sh` を実行してから本体をビルドします。root CIはstableでfmt、Clippy、cargo test、release buildを行いますが、`ui/` のコンパイル・bundle、ブラウザー起動、E2E、visual testは含みません。UI crateの独立したlockfileを保ち、依存変更時にroot Cargo形式へ混ぜません。

CIへ新しいUIジョブを加える場合は、まず決定的なSSR/Unitを短い必須jobにし、Chromium E2Eとvisualは別jobに分けます。ドライバー取得失敗など環境エラーを製品失敗として扱わず、ブラウザーjobの再現手順と成果物を残します。`dioxus-test`導入時はバージョンを固定し、安定版Dioxusとの互換性が確認できるまで必須CIにしません。

## 公式資料

- [Dioxus 0.7 Testing and Debugging](https://dioxuslabs.com/learn/0.7/guides/testing/)
- [Dioxus 0.7 Web Testing](https://dioxuslabs.com/learn/0.7/guides/testing/web/)
- [DioxusLabs/dioxus-test](https://github.com/DioxusLabs/dioxus-test)
