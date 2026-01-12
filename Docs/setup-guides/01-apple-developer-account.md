# Apple Developerアカウント登録ガイド
## Street Shopping App - セットアップガイド #1

---

## 必要性

Apple Developerアカウントは以下の機能に必要です：

| 機能 | 必要性 | タイミング |
| --- | --- | --- |
| **App Storeへの公開** | ✅ 必須 | リリース前（Week 4） |
| **TestFlightでのテスト配布** | ✅ 必須 | Week 3〜4 |
| **Push通知（APNs）** | ⚪ 任意 | Ver 1.1以降 |
| **In-App Purchase** | ⚪ 任意 | 将来的に |

---

## 料金

| プログラム | 年額 | 対象 |
| --- | --- | --- |
| **個人** | $99（約12,000円） | 個人開発者 |
| **組織** | $99（約12,000円） | 企業・団体 |

**支払い方法**: クレジットカード、デビットカード

**更新**: 毎年自動更新（設定で解除可能）

---

## 登録手順

### ステップ1: Apple IDの準備

1. **Apple IDを作成**（まだお持ちでない場合）
   - https://appleid.apple.com/
   - 普段使用しているApple IDでも可

2. **2ファクタ認証を有効化**（必須）
   - Apple ID管理ページ → セキュリティ
   - 信頼できる電話番号を追加

---

### ステップ2: Apple Developer Programへの登録

1. **Apple Developer登録ページにアクセス**
   - https://developer.apple.com/programs/enroll/

2. **「Start Your Enrollment」をクリック**

3. **Apple IDでサインイン**

4. **アカウントタイプを選択**
   - 個人開発の場合: **「Individual / Sole Proprietor」**を選択
   - 企業の場合: 「Company / Organization」を選択

5. **個人情報の入力**
   - 氏名（本名）
   - 住所
   - 電話番号
   - 生年月日

6. **Developer Agreement（開発者規約）に同意**
   - 規約を確認
   - 「Agree」にチェック

7. **支払い情報の入力**
   - クレジットカード情報
   - 請求先住所

8. **登録完了**
   - 決済完了後、数分〜48時間以内にアカウントが有効化
   - 登録メールアドレスに確認メールが届く

---

## 登録後の確認

### Apple Developer Portalへのアクセス

1. https://developer.apple.com/ にアクセス
2. 右上の「Account」をクリック
3. Apple IDでサインイン
4. ダッシュボードが表示されれば成功

### 確認できる情報
- Certificates（証明書）
- Identifiers（App ID）
- Profiles（プロビジョニングプロファイル）
- Devices（テストデバイス）

---

## 次のステップ

アカウント登録後、以下の作業が必要になります：

### Week 3-4（テスト配布時）

1. **App IDの作成**
   - Bundle ID: `com.yourname.street-shopping-app`
   - 機能の有効化（Push通知など）

2. **証明書の作成**
   - Development Certificate（開発用）
   - Distribution Certificate（配布用）

3. **プロビジョニングプロファイルの作成**
   - Development Profile（実機テスト用）
   - App Store Profile（リリース用）

4. **テストデバイスの登録**
   - 実機のUDIDを登録
   - TestFlightテスト用

### Week 4（リリース前）

1. **App Store Connectでアプリ登録**
   - https://appstoreconnect.apple.com/
   - アプリ名、カテゴリ、説明文
   - スクリーンショット
   - プライバシーポリシー

2. **TestFlightでベータテスト**
   - 内部テスター（最大100人）
   - 外部テスター（最大10,000人）

3. **App Store審査の申請**
   - 審査ガイドラインの確認
   - アプリの提出

---

## よくある質問

### Q1. 登録にどのくらい時間がかかりますか？
**A**: 通常は数分で完了しますが、アカウントの有効化に最大48時間かかる場合があります。

### Q2. 領収書はもらえますか？
**A**: はい。決済後、登録メールアドレスに領収書が送られます。Apple IDのページからもダウンロード可能です。

### Q3. 年額$99はいつ更新されますか？
**A**: 登録日から1年後に自動更新されます。自動更新をオフにすることも可能です。

### Q4. 途中で解約できますか？
**A**: はい。ただし、払い戻しはありません。有効期限まではサービスを利用できます。

### Q5. 個人から組織に変更できますか？
**A**: 可能ですが、一度解約して再登録が必要です。既存アプリの移行も必要になります。

---

## 注意事項

### ⚠️ 重要な注意点

1. **本名登録が必須**
   - App Storeに表示される開発者名は本名になります
   - ペンネームやニックネームは使用不可

2. **審査に時間がかかる場合がある**
   - 通常は即座に承認されますが、場合によっては数日かかることも
   - 余裕を持って登録してください

3. **2ファクタ認証は必須**
   - Apple Developerアカウントには2FA必須
   - 事前に設定しておいてください

4. **返金不可**
   - 一度支払った年会費は返金されません
   - 登録前に本当に必要か確認してください

---

## タイムライン

プロジェクトスケジュールに合わせた登録タイミング：

| 週 | タスク | 期限 |
| --- | --- | --- |
| **Week 1-2** | Apple Developerアカウント登録 | 1/26まで |
| **Week 3** | 証明書・プロファイル作成 | 2/2まで |
| **Week 4** | App Store Connect設定 | 2/9まで |
| **リリース準備** | 審査申請 | 2/12 |

**推奨**: **Week 1-2の間に登録完了**することをお勧めします。

---

## 参考リンク

- [Apple Developer Program - 公式](https://developer.apple.com/programs/)
- [Apple Developer Program への登録 - Apple公式ガイド](https://developer.apple.com/support/enrollment/)
- [App Store Connect - ヘルプ](https://help.apple.com/app-store-connect/)

---

**作成日**: 2026年1月13日

**次のガイド**: [02-supabase-setup.md](./02-supabase-setup.md)
