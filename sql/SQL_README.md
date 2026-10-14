# Younger系统数据库设计文档

> **校正记录（2026-10-14）**：本文档已按 Flyway 迁移脚本（`db/migration/V1~V10`）校正表数量与结构描述，主要变化：`user_auth` 改为多登录方式模型、`resource` 新增 `sellable`、会员身份改由 `membership_order` 区间判定、视频模块新增课程三表。**如与迁移脚本不一致，以脚本为准。** 

## 一、设计目标与核心理念

### 1.1 业务场景
系统定位为集**资源售卖**与**教学视频**于一体的综合平台，涵盖资讯、桌面/网页应用、视频课程、网页工具等多种内容。业务需求包括：
- 免费/付费/会员专享内容的差异化访问
- 月度/年度会员订阅及自动续期/过期
- 用户单独购买付费资源
- 后台管理员细粒度权限控制（按钮级）

### 1.2 设计哲学
- **模块化与模式一致**：将系统划分为用户认证、权限控制、资源交易、文件实体、业务模块（资讯/应用/视频/网站），每个业务模块内部表结构遵循统一模式，降低学习和维护成本。
- **职责分离**：用户元信息与认证信息分离；资源主表与业务子表分离；文件实体与业务关联分离；订单流水与资产记录分离，确保各组件独立演化。
- **弹性与性能优先**：摒弃物理外键，采用逻辑外键和应用层维护关系，利于分库分表、在线迁移和高并发写入。
- **文件去重与复用**：所有文件（图片、视频、安装包、文档）通过 SHA-256 哈希值去重，避免重复存储；业务通过关联表引用同一文件实体。
- **清晰的权限模型**：RBAC 控制操作权限；资源付费/会员逻辑控制数据访问权限；支持资源级别的操作授权（如 `APPLICATION:MANAGE:xxx`）。

---

## 二、数据库整体架构

### 2.1 模块与表统计（共52张表）

| 模块 | 表数量 | 主要表名 |
|------|--------|----------|
| 用户与认证 | 2 | `user_profile`, `user_auth` |
| 权限控制 | 4 | `role`, `permission`, `user_role_rel`, `role_permission_rel` |
| 资源与交易 | 7 | `resource`, `user_resource`, `resource_permission`, `membership_plan`, `membership_order`, `resource_order`, `resource_order_item` |
| 通用文件实体 | 4 | `file_image`, `file_document`, `file_app`, `file_video` |
| 资讯模块 | 8 | `news`, `news_category`, `news_tag`, `news_tag_rel`, `news_image_rel`, `news_document_rel`, `news_comment`, `news_comment_image_rel` |
| 应用模块 | 9 | `app`, `app_category`, `app_tag`, `app_tag_rel`, `app_banner`, `app_pictorial`, `app_pictorial_image_rel`, `app_file_rel`, `app_document_rel` |
| 视频模块 | 12 | `video`, `video_category`, `video_tag`, `video_tag_rel`, `video_cover_image_rel`, `video_file_rel`, `video_document_rel`, `video_comment`, `video_comment_image_rel`, `video_course`, `video_chapter`, `video_course_item` |
| 网站工具 | 6 | `web`, `web_category`, `web_tag`, `web_tag_rel`, `web_image_rel`, `web_document_rel` |

### 2.2 整体系统结构图 (Mermaid)

下图从宏观视角展示各模块间的依赖和数据流关系，不深入到具体表。

```mermaid
graph TB
    subgraph 用户与认证模块
        User[用户元信息 user_profile]
        Auth[认证信息 user_auth]
        User --- Auth
    end

    subgraph 权限控制模块
        Role[角色 role]
        Perm[权限标识 permission]
        UserRole[用户角色关联 user_role_rel]
        RolePerm[角色权限关联 role_permission_rel]
        User --> UserRole
        UserRole --> Role
        Role --> RolePerm
        RolePerm --> Perm
    end

    subgraph 资源与交易模块
        Resource[资源主表 resource]
        UserResource[用户已购资源 user_resource]
        ResPerm[资源操作权限 resource_permission]
        Plan[会员套餐 membership_plan]
        MemOrder[会员订单 membership_order]
        ResOrder[资源订单 resource_order]
        OrderItem[订单明细 resource_order_item]
        Resource --- UserResource
        Resource --- ResPerm
        User --> UserResource
        User --> MemOrder
        Plan --> MemOrder
        User --> ResOrder
        ResOrder --> OrderItem
        Resource --> OrderItem
        Role --> ResPerm
        User --> ResPerm
    end

    subgraph 通用文件实体模块
        FileImg[图片文件 file_image]
        FileDoc[文档文件 file_document]
        FileApp[应用文件 file_app]
        FileVid[视频文件 file_video]
    end

    subgraph 业务模块
        News[资讯 news]
        App[应用 app]
        Video[视频 video]
        Web[网站工具 web]
    end

    Resource --- News
    Resource --- App
    Resource --- Video
    Resource --- Web

    News -.-> FileImg
    News -.-> FileDoc
    App -.-> FileImg
    App -.-> FileDoc
    App -.-> FileApp
    Video -.-> FileImg
    Video -.-> FileDoc
    Video -.-> FileVid
    Web -.-> FileImg
    Web -.-> FileDoc

    User --> News
    User --> App
    User --> Video
    User --> Web
```

**图例说明**：
- 实线表示强关联（逻辑外键关系）
- 虚线表示通过关联表间接连接（各业务模块均有自己的图片/文档/文件关联表）
- 用户通过 `user_resource`、订单、评论等与资源和业务模块交互

### 2.3 业务模块通用结构图（以应用模块为例）

每个业务模块（news/app/video/web）均采用下图所示的统一附属表模式，只是具体表名前缀不同。

```mermaid
graph TB
    Main[业务主表 app] --- Category[分类表 app_category]
    Main --- TagRel[标签关联表 app_tag_rel] --- Tag[标签表 app_tag]
    Main --- ImgRel[图片关联表 app_image_rel] --- FileImg[图片文件 file_image]
    Main --- DocRel[文档关联表 app_document_rel] --- FileDoc[文档文件 file_document]
    Main --- FileRel[文件关联表 app_file_rel] --- FileApp[应用文件 file_app]
    Main --- Banner[横幅表 app_banner] --- FileImg
    Main --- Pictorial[功能亮点表 app_pictorial]
    Pictorial --- PicImgRel[亮点图片关联表 app_pictorial_image_rel] --- FileImg
```

此模式可平移到资讯、视频、网站工具模块，只需将前缀 `app` 替换为 `news`、`video`、`web`，并根据模块特性增减表（如视频模块有专门的视频文件关联表，资讯有评论体系等）。

---

## 三、核心模块设计详解

### 3.1 用户与认证分离
**表**：`user_profile`（用户元信息）、`user_auth`（认证信息）

- `user_profile` 仅存储展示类信息（昵称、头像、简介等），与权限无关。
- `user_auth` 采用**多登录方式模型**，一条记录 = 一种登录方式，`provider + identifier` 联合唯一（`uk_provider_identifier`）：
  - `provider`：登录方式，`LOCAL`（用户名密码）、`WECHAT`（微信）、`PHONE`（手机验证码）等
  - `identifier`：登录标识（用户名/邮箱/手机号/openid）
  - `credential`：凭证，`LOCAL` 存密码哈希，第三方登录为空
  - `union_id`：微信 unionid，用于多端账号统一；`extra`：第三方原始信息 JSON
- 同一个 `user_profile` 可对应多条 `user_auth`（如同时绑定微信和手机号），登录时按 `provider + identifier` 定位记录。
- **会员身份不冗余在用户表上**：会员有效性由 `membership_order` 的生效区间判定（见 3.3），`user_role_rel` 中的 `ROLE_MEMBER` 角色仅作为可选的功能角色。

### 3.2 RBAC 权限控制
**表**：`role`、`permission`、`user_role_rel`、`role_permission_rel`

- 标准 RBAC 模型，权限标识形如 `user:list`、`video:upload`、`admin:manage`，用于控制菜单、路由和功能按钮。
- 用户通过角色继承权限；超级管理员可通过继承普通管理员权限并额外分配特殊权限。
- 细粒度的资源操作权限（如编辑某个具体视频）由 `resource_permission` 表实现。

### 3.3 统一资源主表与交易系统
**核心表**：`resource`、`user_resource`、`resource_permission`、订单表、会员表

- **`resource`**：所有可售卖内容的聚合根，存储付费类型（`FREE/PAID/VIP`）、`sellable`（是否可单独付费：0 表示只能随组合/课程整体购买）、价格、限时免费区间等。业务表（`news`, `app`, `video`, `web`, `video_course`）通过 `resource_id` 一对一关联，各自只关心专属字段。
- **`user_resource`**：用户已购资源记录，用于鉴权时的快速查询（“是否有权访问该资源”），与订单表职责分离。
- **`resource_permission`**：支持对用户或角色授予特定资源的特定操作（如 `USE`, `MANAGE`），可用于管理后台按钮级控制。
- **订单与会员**：资源订单 (`resource_order` + `resource_order_item`) 记录购买流水；会员订单 (`membership_order`) 记录会员套餐购买记录；`membership_plan` 管理会员套餐动态价格。

**访问控制决策流程**（业务代码）：
1. 资源类型为 `FREE` → 登录即放行。
2. 查询 `user_resource` 是否存在购买记录且未过期。
3. 检查用户是否有效会员：存在 `membership_order` 记录 `status=1` 且当前时间在 `start_time ~ end_time` 区间内，且资源类型为 `PAID` 或 `VIP`。会员校验结果建议缓存（Redis 或登录态中），避免每次请求都查订单表；若后续需要高频判断，可加冗余字段（注意需用新迁移脚本添加）。
4. 检查资源是否处于限时免费时段 (`free_start_time <= NOW() <= free_end_time`)。
5. 以上都不满足则拒绝访问。

### 3.4 通用文件实体与关联表
**表**：`file_image`, `file_document`, `file_app`, `file_video`（均以 `file_` 前缀命名）

- 每种文件存储自己的元信息（哈希、大小、URL、分辨率等），通过 `hash` 唯一索引防重。
- 业务表不直接存储文件 URL，而是通过专门的关联表连接，例如 `news_image_rel` 关联新闻和图片，并用 `purpose` 字段说明用途（封面/插图/截图等）。
- 好处：存储迁移（如切换 CDN）时只需修改文件实体表的 URL；同一文件可被多个业务复用；上传时可自动查重。

### 3.5 业务模块统一模式（以资讯为例）
资讯模块包含以下表：
- `news` 主表（含资源关联、分类关联、统计计数等）
- `news_category` 分类表
- `news_tag` + `news_tag_rel` 标签体系
- `news_image_rel` 图片关联（`purpose` 区分封面/插图）
- `news_document_rel` 文档关联（存储 Markdown 正文等）
- `news_comment` + `news_comment_image_rel` 评论体系（支持楼中楼、点赞踩）

应用、网站工具模块也完全遵循此模式，仅在具体特性字段上有所差异。

视频模块在此模式之外额外包含**课程体系**（3 张表）：

- `video_course`：课程主表，自带 `resource_id` 承载**整课收费**（购买课程 = 购买该 resource）
- `video_chapter`：章节表，`course_id + sort_order` 排序
- `video_course_item`：章节视频关联表，`access_type` 控制课程内访问策略（`INHERIT` 继承课程 / `FREE` 免费 / `PAID` 单独收费（配 `price`）/ `VIP` 会员免费）
- `video` 表另新增 `trial_seconds` 字段，支持"前 N 秒免费试看"

---

## 四、为什么不使用物理外键？

本数据库所有表均未设置 `FOREIGN KEY` 约束，而是通过逻辑外键（字段命名 + 应用层维护）实现表间关联，原因如下：
1. **性能**：高并发写入时避免外键检查开销。
2. **灵活性**：便于在线 DDL（如拆分表）、数据归档、分库分表。
3. **容错性**：允许应用层进行批量操作时的短暂不一致，可通过定时任务补偿。
4. **微服务/跨库演进**：物理外键会成为数据库拆分时的重大阻碍。

保障措施：在应用层使用事务、编码规范、定期数据校验确保最终一致性。

---

## 五、命名规范与约定

- **表名**：小写蛇形，关联表使用 `_rel` 后缀（如 `news_image_rel`），文件实体表以 `file_` 开头。
- **字段名**：全小写下划线，关联字段命名为 `{目标表名}_id`。
- **主键**：统一 `id BIGINT AUTO_INCREMENT`。
- **时间字段**：`created_time`、`updated_time`（ON UPDATE）、`publish_date`、`free_start_time` 等语义明确。
- **状态**：`status` 为 TINYINT，注释内标明枚举。
- **布尔**：`is_` 开头，`TINYINT(1)` 存储。
- **去重**：文件表使用 `hash` 字段建立唯一索引。

---

## 六、优缺点分析

### 优点
1. **高度模块化和一致性**  
   四个业务模块的表结构模式完全一致，开发者学习一个即可触类旁通，开发效率高，维护成本低。

2. **职责清晰，耦合度低**  
   用户信息与认证分离、资源主表与业务子表分离、文件实体与业务关联分离、订单流水与资产记录分离，每层职责单一，易于修改和扩展。

3. **强大的权限体系**  
   通过 RBAC + 资源操作授权 + 付费/会员逻辑，可灵活控制从页面菜单到具体资源按钮的各级权限。

4. **文件去重与统一管理**  
   利用哈希唯一索引，从数据库层面杜绝重复文件；统一管理所有文件的元数据，迁移和监控非常便利。

5. **弹性与性能**  
   逻辑外键避免了物理外键的性能损耗和迁移障碍，适合高并发和未来水平扩展。

### 缺点及应对
1. **查询复杂度较高**  
   业务数据分散在多张关联表中，一个详情接口可能需要多次联表查询。  
   *对策*：使用 Redis 缓存组装后的数据、视图或应用层聚合减少查询次数。

2. **数据一致性依赖应用层**  
   由于没有物理外键，删除业务记录时需要手动删除关联数据，容易产生孤儿记录。  
   *对策*：封装统一的 Service 层删除逻辑；定期运行数据巡检脚本清理孤儿数据。

3. **计数冗余字段风险**  
   点赞数、评论数等冗余字段可能在并发下出现偏差。  
   *对策*：采用异步更新或定期对账；关键场景可实时从明细表 count。

4. **表数量较多**  
   49 张表对小型项目可能显得繁重。  
   *对策*：根据实际业务需求，某些模块（如网站工具）可后续启用，初期只需创建核心表。

---

## 七、Flyway 数据库版本管理

自当前版本起，所有表结构变更统一由 Flyway 管理，不再手工执行 SQL。

### 7.1 目录与命名规范

- 脚本目录：`src/main/resources/db/migration/`，按业务模块分子目录存放（Flyway 会递归扫描子目录，`locations` 无需额外配置）
- 命名规范：`V<主版本>.<次版本>.<顺延号>__<描述>.sql`，如 `V1.1.1__add_user_login_log.sql`
- 版本段含义：
  - **主版本**：重大结构调整时才升（当前为 1，不轻易动）
  - **次版本**：一批变更的批次号，如 1.1 表示第一批变更
  - **第三段**：批次内逐个顺延，每加一个迁移脚本 +1
- **当前进度**：初始结构为 `1.0.0 ~ 1.0.9`；下一次变更从 `V1.1.1` 开始，之后 `V1.1.2`、`V1.1.3` …同一批变更做完，下一批从 `V1.2.1` 开始
- 已应用过的脚本禁止修改（校验和不一致会启动失败），需要调整时新增脚本；执行顺序由版本号数值决定，与目录名无关

### 7.2 已有脚本（初始结构，共 52 张表）

| 脚本 | 内容 |
|------|------|
| `common/V1.0.0__file_tables.sql` | 通用文件实体表（4 张） |
| `common/V1.0.1__resource_tables.sql` | 资源与订单表（5 张） |
| `system/V1.0.2__rbac.sql` | RBAC 权限体系（4 张） |
| `user/V1.0.3__user_profile.sql` | 用户元信息表（1 张） |
| `user/V1.0.4__user_auth.sql` | 用户认证表（1 张） |
| `user/V1.0.5__membership.sql` | 会员套餐与订单（2 张） |
| `app/V1.0.6__app.sql` | 应用模块（9 张） |
| `news/V1.0.7__news.sql` | 资讯模块（8 张） |
| `video/V1.0.8__video.sql` | 视频模块（12 张，含课程表） |
| `web/V1.0.9__web.sql` | 网站工具模块（6 张） |

### 7.3 本地库的初始化状态

- `younger` 库已由 Flyway 全量重建，`flyway_schema_history` 中 V1~V10 均为真实执行记录（旧的基线标记已随重建清除）
- `application.yml` 仍保留 `baseline-on-migrate: true` / `baseline-version: 1`，用于应对其他环境中“库中已有表但无历史表”的情况；全新空库则从 V1 正常完整执行

### 7.4 日常使用

1. 新增表/字段/索引：在对应模块目录下新增 `V<n>__xxx.sql`（版本号顺延）
2. 重启应用自动执行；执行记录查询：`SELECT * FROM flyway_schema_history;`
3. 原 `sql/younger.sql` 与迁移脚本内容重复，仅作设计参考保留，建议后续归档

---

## 八、快速上手路径

1. 先理解 `resource` 表：所有内容都是资源，付费属性由此表统一管理。
2. 弄清用户权限链路：`user_profile` → `user_auth` → `user_role_rel` → `role` → `role_permission_rel` → `permission`。
3. 以“应用 (`app`)”模块为模板，掌握其分类、标签、Banner、功能亮点、文件关联、文档关联等配套表。
4. 文件操作流程：上传 → 计算 SHA-256 → 查 `file_xxx` 表 → 存在则复用，不存在则插入 → 写入业务关联表。
5. 鉴权流程：粗粒度（RBAC）→ 资源级（付费/会员/购买）→ 细粒度（`resource_permission`）。

---

## 九、结语

本数据库设计遵循 **高内聚、低耦合** 原则，通过模式化结构、清晰的职责划分和逻辑外键策略，构建了一个稳健且易于扩展的数据基础。尽管牺牲了一定的查询直读性，但换来了长远的可维护性和性能弹性。开发者可在此基础上安心进行业务迭代，随着系统成长，这套设计依然能够从容支撑。