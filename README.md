# 小诸油耗

作者：吊儿郎当

个人车主用的油耗记录工具。记下每次加油，用加满到加满的方法计算百公里油耗，并查看油费。数据留在手机里，不要求注册。

远程仓库：[xiaozhu-fuel](https://github.com/Zukelo/xiaozhu-fuel)

本地目录名是 `xiaozhu_fuel_log`。包名使用 `com.xiaozhu.fuellog`。

## 技术选型

- 平台：仅 iOS，最低 iOS 17
- 界面：Swift、SwiftUI
- 存储：SwiftData，只保存车辆和加油记录
- 图表：Swift Charts
- 导出：CSV，经系统分享面板
- 油耗计算：纯函数，不依赖数据库

当前仓库是 M0：需求、口径、目录和项目规则。还没有 Xcode 工程，也没有业务代码。

## 边界

这一版要做的是车辆、加油记录、加满法油耗和简单统计。趋势图和 CSV 导出排在后面。不做 Android、账号、云同步、加油提醒和广告。

统计数字在界面上写明口径。平均油耗用总油量除以总里程。本月油费按加油日期汇总。

## 目录

```text
xiaozhu_fuel_log/
├── README.md
├── .gitignore
├── .cursor/rules/          始终生效的实现规则
├── docs/                   需求、口径、校验、页面
├── XiaozhuFuel/
│   ├── App/                入口和 Tab
│   ├── Features/           首页、记录、统计、车辆、设置
│   ├── Domain/             模型、校验、加满法
│   ├── Data/               SwiftData 与 CSV
│   └── Design/             共用展示
└── XiaozhuFuelTests/       与文档编号对应的单元测试
```

每个目录里的 README 说明三件事：这里放什么、不放什么、对应哪份文档。

`Features` 只放对应页面。校验和油耗不进界面文件。`Data` 不写油耗公式。`Design` 不访问数据库。

## 文档

| 文档 | 内容 |
| --- | --- |
| [docs/requirements.md](docs/requirements.md) | 产品范围、优先级、里程碑 |
| [docs/data-model.md](docs/data-model.md) | 车辆、加油记录、推导出的区间 |
| [docs/fuel-calculation.md](docs/fuel-calculation.md) | 加满法口径和可执行用例 |
| [docs/validation.md](docs/validation.md) | 字段、默认值、拒绝和提示 |
| [docs/information-architecture.md](docs/information-architecture.md) | 页面线框和跳转 |
| [docs/research.md](docs/research.md) | 待验证假设和访谈提纲 |

## 实现规则

写 Swift 时遵守：

- [.cursor/rules/code-comments.mdc](.cursor/rules/code-comments.mdc)：文件头写作者「吊儿郎当」，类型和函数写清用途、输入、输出和失败结果
- [.cursor/rules/performance.mdc](.cursor/rules/performance.mdc)：同一辆车排序一次、单遍扫描，统计不另存一份
