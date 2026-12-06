app-subtitle = Web page change monitor

language-label = Language

language-japanese = Japanese

language-english = English

connection-api_failed = Could not load status: { $error }

connection-realtime_connected = Live notifications connected

connection-reconnecting = Reconnecting notifications

action-refresh_now = Refresh now

action-open = Open

action-history = History

summary-registered_targets = Tracked targets

summary-healthy = Healthy

summary-needs_attention = Needs attention

targets-title = Tracked targets

targets-last_updated = Last updated: { $time }

targets-loading = Loading status…

targets-fetch_error = Could not load status: { $error }

targets-export_csv = Export as CSV

targets-table_label = Tracked target statuses

targets-search_placeholder = Search by ID or URL

filter-status_label = Filter by status

filter-status-all = All statuses

filter-status-ok = Healthy

filter-status-failed = Failed

filter-status-not_checked = Not checked

filter-sort_label = Sort order

filter-sort-id = ID

filter-sort-status = Failures first

filter-sort-last_attempted = Most recent attempt

filter-sort-last_updated = Most recent change

filter-refresh_label = Refresh interval

filter-refresh-seconds = { $count ->
    [one] Every { $count-display } second
    *[other] Every { $count-display } seconds
}

filter-reset = Reset filters

targets-visible_count = { $count ->
    [one] Showing { $count-display } of { $total } target
    *[other] Showing { $count-display } of { $total } targets
}

table-target = Target

table-status = Status

table-last_attempted = Last attempt

table-last_success = Last success

table-last_change = Last change

table-error = Error

table-history = History

empty-status_loading = Loading status…

empty-no_targets = No targets are configured. Add targets to the configuration file.

empty-no_filter_match = No targets match these filters.

status-ok = Healthy

status-failed = { $count ->
    [one] Failed ({ $count-display } consecutive failure)
    *[other] Failed ({ $count-display } consecutive failures)
}

status-not_checked = Not checked

notification-title = Recent notifications

notification-latest_count = { $count ->
    [one] Latest { $count-display } notification received while this page is open
    *[other] Latest { $count-display } notifications received while this page is open
}

notification-clear = Clear

notification-browser-enable = Enable browser notifications

notification-browser-disable = Disable browser notifications

notification-browser-enabled = Browser notifications are enabled (shown while this tab is in the background).

notification-browser-disabled = Browser notifications are disabled.

notification-browser-denied = Browser notifications are blocked. Allow them in this site's settings.

notification-browser-unsupported = Notifications are not available in this browser.

notification-browser-title = Patrol

notification-browser-body = { $id } — { $event }

notification-browser-error = Browser notification issue: { $error }

notification-filter-target = Target

notification-filter-all_targets = All targets

notification-filter-event = Event

notification-filter-all_events = All events

notification-event-changed = Content changed

notification-event-poll_failed = Polling failed

notification-event-poll_recovered = Polling recovered

notification-export_csv = Export notifications as CSV

notification-empty = There are no notifications to show.

notification-event_heading = { $event } · { $id }

notification-open_target = Open target

summary-title = Monitoring summary

summary-current = Current polling results

history-title = Change history

history-for_target = Change history for { $id }

history-close = Close

history-loading = Loading history…

history-fetch_error = Could not load history: { $error }

history-retry = Retry

history-empty = There is no change history.

history-page_range = { $count ->
    [0] There is no change history
    [one] Showing changes { $start }–{ $end } of { $count-display }
    *[other] Showing changes { $start }–{ $end } of { $count-display }
}

history-newer = Newer changes

history-older = Older changes

history-diff = Changes

history-diff_truncated = Changes (comparing the saved leading portions)

history-diff_too_large = The diff is too large to calculate. Showing the saved content instead.

history-previous_missing = The previous content is not available in history.

history-before = Before

history-after = After

history-saved_content = Saved content

history-saved_content_truncated = Saved content (first 4 KiB)

api-timeout = The API did not respond within 10 seconds

api-http_error = The server returned HTTP { $status }

api-request_error = Could not connect to the server

api-invalid_response = Could not read the server response
