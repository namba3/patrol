# UIテストシナリオ

本一覧は `ui/src/main.rs` と `ui/assets/main.css` に現存する動作から整理した将来のテスト計画です。記載したケースは未実装です。テスト階層とfixture方針は[Dioxus UIテスト設計](dioxus-ui-testing.md)、準備状況と課題は[導入準備状況](dioxus-test-readiness.md)を参照してください。

準備状況: **Ready** は現状のpure Rust/test境界で作成可能、**Minor Changes** は識別性やfixtureなどの小変更が必要、**Refactoring Required** は境界整理が先、**Blocked** はフレームワーク/外部環境条件待ちです。Priority P1は重要なユーザー操作、P2は主要分岐、P3は補助的な回帰です。

| Test ID | 対象 | Given | When | Then / 目的 | 推奨階層・ツール | 優先度 | 準備 | 前提条件 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| UI-001 | 状態テーブル初期表示 | fixtureにok/failed/not_checked各1件 | 初回status取得成功 | 行、状態ラベル、summary件数、更新時刻が一致 | Integration/Playwright + fixture API | P1 | Minor Changes | API応答fixture、UI build |
| UI-002 | 手動更新 | 既存の状態とfixture API | 「今すぐ更新」を押し新応答を返す | 行と件数が更新しerror表示が消える | Component将来dioxus-test、Web E2E | P1 | Blocked | UI操作APIのPoC、fixture server |
| UI-003 | APIエラー | status APIがHTTP errorまたは不正JSON | 初回取得または手動更新 | 接続/取得エラーを表示し、前の状態を維持 | Integration + Playwright | P1 | Minor Changes | HTTP応答の制御 |
| UI-004 | 検索 | 複数ID/URLを含む状態fixture | 検索文字列を入力 | 大文字小文字を問わずID/URL部分一致し表示件数が変わる | Unit + Component | P1 | Ready | `filtered_statuses` test。UI操作はtestability確認 |
| UI-005 | 状態フィルター | ok/failed/not_checkedのfixture | statusを選択 | 選択状態だけ表示され全件数と表示数を区別 | Unit + Component | P1 | Ready | filter計算のRust test |
| UI-006 | sortとreset | sort/search/statusを変更したfixture | resetを押す | 検索・状態・sortが初期値に戻りrefresh間隔は維持 | Unit + Component | P1 | Ready | pure state計算。UI event検証は将来 |
| UI-007 | Props変更 | StatusRow/EventCardのProps fixture | locale/status/event値を差し替え | 新Propsに応じラベルとURL表示が変わる | Component / dioxus-test候補 | P2 | Blocked | 対応版確認後PoC |
| UI-008 | empty/loading/no match | status初期ロード、空配列、検索不一致を個別に用意 | 画面を描画 | loading、no targets、no filter matchを区別 | Render SSR + Component | P1 | Minor Changes | SSR feature/UI crate test経路確認 |
| UI-009 | 言語切替 | ja/en catalogと既知画面 | locale select変更、再読込 | 表示言語とdocument langが変わり選択が保存される | Unit + Playwright | P1 | Minor Changes | 独立browser context、永続化制御 |
| UI-010 | status polling interval | APIが連続して異なる状態を返す | refresh間隔を選択 | 選んだ間隔で更新され、保存後も選択が復元 | Web E2E | P2 | Refactoring Required | timerを制御できる境界とruntime検証 |
| UI-011 | notification受信/再接続 | WS fixtureがeventを送り切断 | 接続・切断を発生させる | 新着順で最大20件、接続状態が更新し再接続待ちとなる | Integration + Web E2E | P1 | Refactoring Required | controllable WS fake、timer制御 |
| UI-012 | event filter/clear/CSV | changed/failed/recovered event fixture | target/eventを絞り、clear/export | 該当eventのみ表示、clearで0件、CSVが列挙内容と一致 | Unit + Web E2E | P1 | Minor Changes | blob downloadはbrowser test、CSVはpure test |
| UI-013 | CSV式無害化 | 数式記号始まりや引用符/改行を含む状態/通知 | CSVを作成 | spreadsheet formulaを無害化しCSV quotingを保つ | Unit cargo test | P1 | Ready | `csv_field`等のUI crate単体実行 |
| UI-014 | 履歴dialog open/close | status fixtureとhistory応答 | 行の履歴ボタン、closeを操作 | 対象IDのloadingから履歴表示へ進みdialogが閉じる | Component / Playwright | P1 | Minor Changes | aria dialog semantics、fixture API |
| UI-015 | 履歴ページング | 2ページ以上のHistoryPage fixture | older/newerを選ぶ | offsetと内容が切替わり端点ボタンが無効化 | Component + Integration | P1 | Minor Changes | status API fixtureと遅延制御 |
| UI-016 | 履歴エラー/retry | history APIが一度失敗し次に成功 | Retryを押す | errorを解除し同じoffsetを再取得して表示 | Integration + Playwright | P1 | Minor Changes | 応答順序固定 |
| UI-017 | 履歴差分境界 | 空、同一、大差分、4KiB切詰めを含む履歴fixture | 履歴を表示 | 行差分または本文表示へ規模に応じて切替え、truncated状態を示す | Unit + Render | P2 | Ready | `history_diff` unit cases |
| UI-018 | 安全なURL | http/httpsと他schemeのURL fixture | status rowを描画 | HTTP(S)だけlinkになりtarget/relを満たす | Unit + Render | P1 | Ready | `safe_http_url` test |
| UI-019 | アクセシブル操作 | 画面fixture | role/nameで検索、select、history操作 | 翻訳localeに依存しない意味的操作で識別できる | Web E2E / Playwright | P2 | Minor Changes | 検索labelとdialog role/name整備 |
| UI-020 | responsive layout | 代表fixture、320/390/768/1280px viewport | UIを表示しtable領域を操作 | breakpointでカードが積み重なり、表は領域内scroll可能 | Visual + Web E2E | P2 | Minor Changes | 固定viewport/font/browser、baseline |
| UI-021 | 空・大量データ | 0件、通常件数、数百件の固定status/event | 表示・検索・絞込 | 空案内が適切で、件数と主要操作が破綻しない | Unit + Web E2E | P2 | Minor Changes | fixture生成。性能閾値は計測後設定 |
| UI-022 | summary境界 | status各状態のfixture | 画面を描画 | failedとnot_checkedが要対応数に含まれ、合計が一致 | Unit + Render | P1 | Ready | summary計算のテスト可能性 |
| UI-023 | ダークテーマ | 現行dark CSS | desktop/mobileで表示 | contrastやoverflowの重大な崩れを確認 | Visual | P3 | Minor Changes | screenshot環境と基準画像 |
| UI-024 | API表示とUI callbackの分離 | history/status fixtureを個別に制御 | 複数の成功/失敗順で更新 | 古い非同期応答が現在のdialog/選択を誤更新しない | Integration + Component | P2 | Refactoring Required | request generation/cancellation仕様の確認 |
| UI-025 | ブラウザー通知と更新行強調 | WebSocket fixtureがchanged/poll_failedを送り、通知許可状態とタブ表示状態を制御 | 背面タブで通知許可を有効にし、changedを受信。前面では同じchangedを受信 | 背面ではchanged/poll_failedだけ通知し、前面では通知一覧と対応行だけを4秒強調。拒否/非対応時も画面内通知が使え、reduced-motionでは点滅しない | Web E2E + Visual | P1 | Refactoring Required | Notification APIの許可制御、WebSocket fixture、reduced-motion設定 |

優先実装順はUI-013、UI-018、UI-004〜006、UI-022の純関数テスト、次にUI-001/003/014〜016のfixture付き操作です。`dioxus-test`適合を確認できるまではComponentテストの想定APIを固定せず、該当シナリオはPlaywrightか通常のRust関数テストで実装します。テーマや画面寸法は現在のCSS定義からケースを挙げた段階で、実際のレイアウト結果を検証済みとは扱いません。

UI-025はブラウザーAPIとWebSocketの状態を制御するWeb E2Eとして追加しました。現時点ではfixture/E2E基盤がないため未実行です。
