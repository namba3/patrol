app-subtitle = Webページ変更モニター

language-label = 表示言語

language-japanese = 日本語

language-english = 英語

connection-api_failed = 状態を取得できませんでした: { $error }

connection-realtime_connected = リアルタイム通知に接続中

connection-reconnecting = 通知を再接続しています

action-refresh_now = 今すぐ更新

action-open = 開く

action-history = 履歴

summary-registered_targets = 登録対象

summary-healthy = 正常

summary-needs_attention = 要確認

targets-title = 巡回対象

targets-last_updated = 最終更新: { $time }

targets-loading = 状態を読み込んでいます…

targets-fetch_error = 状態を取得できませんでした: { $error }

targets-export_csv = CSVを書き出す

targets-table_label = 巡回対象の状態一覧

targets-search_placeholder = IDまたはURLを検索

filter-status_label = 状態で絞り込み

filter-status-all = すべての状態

filter-status-ok = 正常

filter-status-failed = 失敗

filter-status-not_checked = 未確認

filter-sort_label = 並び順

filter-sort-id = ID順

filter-sort-status = 失敗を優先

filter-sort-last_attempted = 最終試行が新しい順

filter-sort-last_updated = 最終変更が新しい順

filter-refresh_label = 自動更新間隔

filter-refresh-seconds = { $count }秒ごと

filter-reset = 条件をリセット

targets-visible_count = { $count ->
    *[other] { $total }件中{ $count-display }件を表示
}

table-target = 対象

table-status = 状態

table-last_attempted = 最終試行

table-last_success = 最終成功

table-last_change = 最終変更

table-error = エラー

table-history = 履歴

empty-status_loading = 状態を読み込んでいます…

empty-no_targets = 巡回対象がありません。設定ファイルに対象を追加してください。

empty-no_filter_match = 条件に一致する対象がありません。

status-ok = 正常

status-failed = { $count ->
    *[other] 失敗（連続{ $count-display }回）
}

status-not_checked = 未確認

notification-title = 最近の通知

notification-latest_count = { $count ->
    *[other] この画面を開いている間の最新{ $count-display }件を表示
}

notification-clear = 消去

notification-browser-enable = ブラウザー通知を有効化

notification-browser-disable = ブラウザー通知を無効化

notification-browser-enabled = ブラウザー通知は有効です（タブが背面のときに通知します）。

notification-browser-disabled = ブラウザー通知は無効です。

notification-browser-denied = ブラウザー通知がブロックされています。サイトの設定から許可してください。

notification-browser-unsupported = このブラウザーでは通知を利用できません。

notification-browser-title = Patrol

notification-browser-body = { $id } — { $event }

notification-browser-error = ブラウザー通知で問題が発生しました: { $error }

notification-filter-target = 対象

notification-filter-all_targets = すべての対象

notification-filter-event = イベント

notification-filter-all_events = すべてのイベント

notification-event-changed = 内容変更

notification-event-poll_failed = 巡回失敗

notification-event-poll_recovered = 巡回復旧

notification-export_csv = 通知をCSV保存

notification-empty = 表示できる通知はありません。

notification-event_heading = { $event } · { $id }

notification-open_target = 対象を開く

summary-title = 監視サマリー

summary-current = 現在の巡回結果

history-title = 変更履歴

history-for_target = { $id } の変更履歴

history-close = 閉じる

history-loading = 履歴を読み込んでいます…

history-fetch_error = 履歴を取得できませんでした: { $error }

history-retry = 再試行

history-empty = 変更履歴はありません。

history-page_range = { $count ->
    [0] 変更履歴はありません
    *[other] { $count-display }件中{ $start }〜{ $end }件を表示
}

history-newer = 新しい履歴

history-older = 古い履歴

history-diff = 差分

history-diff_truncated = 差分（保存された先頭部分同士の比較）

history-diff_too_large = 行数が多いため差分計算を省略しました。保存された本文を表示します。

history-previous_missing = 変更前の内容は履歴にありません。

history-before = 変更前

history-after = 変更後

history-saved_content = 保存された内容

history-saved_content_truncated = 保存された内容（先頭4 KiB）

api-timeout = API応答が10秒以内にありませんでした

api-http_error = サーバーがHTTP { $status }を返しました

api-request_error = サーバーに接続できませんでした

api-invalid_response = サーバーからの応答を読み取れませんでした
