# FaceCheck

FaceCheck 是一款面向学生课堂签到场景的 HarmonyOS 应用 Demo。项目当前聚焦学生端流程：登录、查看课程、录入本地人脸、活体检测、人脸比对、签到记录和个人统计。

## 当前状态

- 平台：HarmonyOS，ArkTS
- 设备：平板优先，兼容手机竖屏基础布局
- 目标 SDK：HarmonyOS 6.0.2
- 主模块：`entry`
- 最小验证项目：`camera-preview-minimal`
- 原型参考：`prototype`

当前主流程已经打通：

1. 登录学生账号
2. 打开前置摄像头录入本地基准人脸图
3. 在签到窗口内启动活体检测
4. 活体检测通过后重新采集当前人脸
5. 使用本地基准图和当前人脸图进行真实人脸比对
6. 比对通过后写入签到记录

## 测试账号

| 学号 | 密码 | 姓名 |
| --- | --- | --- |
| `202440011987` | `root` | 戴奇威 |
| `202440011111` | `root` | root |

## 功能说明

### 学生端页面

- 首页：学生信息、录脸状态、今日课程、签到入口
- 记录：展示签到成功和失败记录
- 个人：个人信息、出勤统计、我的课表、隐私政策、退出登录
- 设置：通知、深色模式、演示签到窗口、识别模式、本机人脸数据清除
- 登录：学号和密码登录
- 人脸录入：前置摄像头预览并保存本地基准人脸图
- 活体检测：调用系统活体检测流程
- 人脸识别：采集当前人脸并调用人脸比对接口

### 签到规则

- 课程开始前：显示未开始签到
- 课程开始后 10 分钟内：允许签到
- 超过课程开始后 10 分钟：显示未签到
- 已成功签到：显示已签到
- 同一课程同一天成功签到后不允许重复成功签到

失败记录会保留，但缺勤统计按课程和日期去重；只有课程错过签到窗口且未成功签到时才计入缺勤。

## 真实人脸流程

项目按真实接口职责拆分三段：

### 1. 人脸录入

录入阶段只做前置摄像头采集和本地保存：

- 打开前置摄像头
- 截取当前预览画面
- 保存为当前学生的本地基准人脸图
- 写入人脸录入状态

录入阶段不调用活体检测或人脸比对接口。

### 2. 活体检测

签到时先调用系统活体检测流程：

- 启动活体检测
- 系统打开摄像头完成真人检测
- 检测通过后进入人脸比对
- 检测失败则写入失败记录

### 3. 人脸比对

活体检测通过后重新采集当前人脸：

- 读取本地基准人脸图
- 采集当前人脸图
- 调用 `@hms.ai.face.faceComparator`
- 相似度阈值为 `0.75`
- `isSamePerson === true` 且相似度达标时签到成功

## 数据与隐私

- 登录状态、人脸录入状态、签到记录通过 Preferences 保存
- 人脸状态和签到记录按学生隔离
- 本地基准人脸图保存在应用本机目录
- 应用不上传人脸图
- 签到记录不保存人脸图片
- 设置页可清除当前学生的本机人脸数据

## 目录结构

```text
FaceCheck
├── AppScope
├── entry
│   └── src/main/ets
│       ├── data
│       │   ├── AccountData.ets
│       │   └── CourseData.ets
│       ├── models
│       │   └── FaceCheckModels.ets
│       ├── pages
│       │   └── Index.ets
│       └── services
│           ├── AccountService.ets
│           ├── AttendanceService.ets
│           ├── CameraPermissionService.ets
│           ├── CourseService.ets
│           ├── FaceCaptureService.ets
│           ├── FaceDemoService.ets
│           ├── FaceReferenceStore.ets
│           ├── FaceService.ets
│           └── PreferenceStore.ets
├── camera-preview-minimal
├── prototype
├── build-profile.json5
├── hvigorfile.ts
└── oh-package.json5
```

## 关键模块

- `Index.ets`：主页面和流程控制
- `AccountData.ets`：Demo 账号
- `CourseData.ets`：课程数据
- `PreferenceStore.ets`：本地持久化
- `CourseService.ets`：课程查询和签到窗口判断
- `AttendanceService.ets`：签到记录、缺勤统计、出勤率
- `FaceCaptureService.ets`：前置摄像头预览和当前帧采集
- `FaceReferenceStore.ets`：本地基准人脸图保存、读取、清除
- `FaceService.ets`：活体检测、人脸比对和演示模式适配

## 构建方式

推荐使用 DevEco Studio 打开项目并构建。

也可以在本机配置好 DevEco Studio 工具链后使用命令行构建：

```powershell
$env:NODE_HOME='D:\DevEco Studio\tools\node'
$env:DEVECO_SDK_HOME='D:\DevEco Studio\sdk'
$env:PATH='D:\DevEco Studio\tools\node;D:\DevEco Studio\tools\ohpm\bin;D:\DevEco Studio\tools\hvigor\bin;' + $env:PATH

ohpm install
hvigorw assembleHap --mode module -p module=entry@default -p product=default
```

构建产物路径：

```text
entry/build/default/outputs/default/entry-default-signed.hap
```

## 真机安装

连接设备后可使用 `hdc` 安装：

```powershell
& 'D:\DevEco Studio\sdk\default\openharmony\toolchains\hdc.exe' install -r 'entry\build\default\outputs\default\entry-default-signed.hap'
& 'D:\DevEco Studio\sdk\default\openharmony\toolchains\hdc.exe' shell aa start -b com.example.myapplication -a EntryAbility
```

## 验收建议

### 登录

- 使用 `202440011987/root` 登录，显示戴奇威
- 使用 `202440011111/root` 登录，显示 root
- 错误密码应提示登录失败
- 退出登录后首页、个人页、设置页不显示学生资料

### 人脸流程

- 未录脸时首页显示人脸录入入口
- 录脸成功后重启 App，仍保持已录入状态
- 清除本机人脸数据后恢复待录入状态
- 签到窗口内完成活体检测后进入人脸比对
- 同一人比对成功写入成功记录
- 非本人或相似度不足写入失败记录

### 签到统计

- 课程窗口内多次失败可保留失败记录
- 同一课程同一天不应重复增加缺勤次数
- 超过签到窗口且未成功签到时计入缺勤

### UI

- 平板布局不拥挤
- 手机竖屏底部导航、卡片、按钮文本不溢出
- 非首页时首页导航图标正常显示

## 说明

本项目是课程设计 Demo，不包含教师端、服务器端和真实账号后端。当前账号、课程和签到数据均为本地演示数据。
