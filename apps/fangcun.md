# 方寸 — 邮票相机

> 拍摄即创作：融合程序化齿孔几何、本地优先 GRDB 存储与 iCloud 同步的复古邮票相机

- Language: zh-CN (Alternate: https://bitsbyteslab.com/en/apps/fangcun.md)
- Canonical URL: https://bitsbyteslab.com/apps/fangcun/
- App Store: https://apps.apple.com/cn/app/%E6%96%B9%E5%AF%B8-%E9%82%AE%E7%A5%A8%E7%9B%B8%E6%9C%BA/id6795181081
- Platform: iOS | Version: v1.1.0 | Bundle ID: com.curry.tang.fangcun
- Core Stack: Swift 6 · GRDB WAL · CJK FTS5 · CKSyncEngine

---

## 产品概览与核心特性

将日常瞬间定格为可收藏的专属邮票。采用原图与归一化裁切坐标分离的无损存档设计，支持任意分辨率完美重建三档邮票锯齿边缘，并内置地图足迹聚合、日历集邮册与桌面小组件。

- 三阶段 Saga 拍摄落盘流水线（Temp → Commit → GRDB WAL + 补偿回滚），确保极端断电零丢图
- 内嵌自研 cjkfts5 中日韩分词器与 Keyset 游标分页，海量手账札记毫秒级全文检索
- 基于 CloudKit CKSyncEngine 的软删除墓碑（Tombstone LWW）多端同步与 App Group 小组件快照

## 工程架构规格 · Technical Spec

- **本地搜索引擎**: Custom Embedded CJK FTS5 SQLite Tokenizer
- **存储与云同步**: GRDB 7 SQLite WAL + CloudKit CKSyncEngine (LWW)
- **无损几何重建**: Normalized Coordinates + Procedural Perforation

## 常见问题 · FAQ

### 方寸的数据如何存储与多端同步？

采用本地优先的 GRDB 7 SQLite WAL 存储与三阶段 Saga 落盘流水线，并通过 Apple CloudKit CKSyncEngine（Tombstone LWW）在你的设备间同步。

### 邮票齿孔裁切会破坏原始照片吗？

不会。应用采用原图与归一化裁切坐标分离的无损存档设计，支持任意分辨率下程序化重建三档邮票锯齿边缘，并内嵌 cjkfts5 分词器支持毫秒级检索。

## 技术支持与隐私声明 · Support & Privacy

如需反馈问题、提交功能建议或查阅隐私说明，请通过 GitHub 主页联系开发者或参考 Apple App Store 产品页的官方隐私标签。
- Developer GitHub: https://github.com/twn39
- App Store: https://apps.apple.com/cn/app/%E6%96%B9%E5%AF%B8-%E9%82%AE%E7%A5%A8%E7%9B%B8%E6%9C%BA/id6795181081
