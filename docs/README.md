# Patrol docs

このディレクトリをプロジェクトのメイン資料として扱います。READMEは概要と最短の起動方法を示す入口です。

## 資料

- [利用方法と設定ファイル](usage.md) — ビルド、起動オプション、TOML設定、巡回結果、WebSocket通知。
- [アーキテクチャと処理の流れ](architecture.md) — domain / application / infrastructureの役割と実行時の流れ。
- [開発ガイド](development.md) — 変更時の設計上の約束、実装の置き場所、現在の制約。
- [Dioxus UIテスト設計](testing/dioxus-ui-testing.md) — テスト階層、責務、fixture、実行方針。
- [Dioxus UIテスト準備状況](testing/dioxus-test-readiness.md) — 現状調査、テスト容易性評価、導入条件と課題表。
- [UIテストシナリオ](testing/ui-test-scenarios.md) — 既存UIに基づく将来のテストケース一覧。

実装と資料に食い違いがある場合は、コードを確認してから資料を更新してください。資料には、実装済みの機能と将来の案を混在させず、未検証の動作を確認済みとして書かないでください。
