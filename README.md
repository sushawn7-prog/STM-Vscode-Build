# STM32 学习与开发环境实践记录 (STM32 Learning Notes)

> 本仓库用于记录学习 STM32 过程中的环境搭建、工具链探索与项目实践心得。从传统的嵌入式开发习惯出发，逐步探索并落地基于 VS Code 的现代化高效开发工作流。

![STM32 三种主流编译与开发方案对比指南](./嵌入式开发方案对比指南.png)

---

## 📖 学习路线与方案总览

在探索 STM32 的开发环境时，主要参考并实践了以下三种基于 VS Code 的开发方案：

| 方案分类 | 核心工具链 / 插件 | 优势特点 | 适用场景 | 参考来源 |
| :--- | :--- | :--- | :--- | :--- |
| **方案一：PlatformIO 集成开发** | VS Code + PlatformIO 插件生态 | 开箱即用，包管理完善，告别传统 Arduino 简陋界面 | 跨平台快速原型验证、轻量级项目验证 | B站教程《Arduino不好用？急速安装Platformio流畅vscode体验》 |
| **方案二：STM32 官方现代插件** | VS Code + STM32 官方插件生态 | ST 官方支持，告别老旧工具，适配 AI 时代现代开发流 | 官方 HAL 库项目、希望低心智负担使用 VS Code 的初学者 | B站教程《太香了！手把手带你用VSCode开发STM32》（波特律动 keysking） |
| **方案三：纯开源现代极客工具链** | CubeMX + CMake + Ninja + Arm GCC + clangd + OpenOCD + Cortex-Debug | 极速构建、完全脱离商业 IDE、零代码红线、深度掌控底层编译与调试流程 | 深入学习嵌入式底层、大型项目工程化、长期主力开发环境 | GitHub 开源教程《csq66666666/vscode-stm32》 |

---

## 🛠️ 方案详情与实战记录

### 1. PlatformIO 方案体验
- **核心定位**：利用 PlatformIO 丰富的嵌入式库和统一工具链管理，在 VS Code 中获得远超原生 Arduino IDE 的编码与烧录体验。
- **实践要点**：
  - 适用于各种开发板与 MCU 的快速适配。
  - 注意国内网络环境下依赖包下载加速与代理配置技巧。

### 2. STM32 官方 VS Code 扩展方案
- **核心定位**：利用 ST 官方推出的全新 VS Code 插件生态，体验现代代码编辑器带来的开发乐趣，逐步替代传统的 Keil 和 STM32CubeIDE。
- **实践要点**：
  - 图形化配置与工程向导更加契合官方生态。
  - 与 AI 辅助编程工具结合紧密，提升日常编码与外设调试效率。

### 3. 现代极客流开源工具链（主力深入实践）
完全脱离商业闭源 IDE，基于全套现代跨平台开源工具构建的高效闭环工作流：

- **工具链分工架构**：
  - **工程生成（脚手架）**：`STM32CubeMX`（6.11+ 原生导出 CMake 工程与 `CMakePresets.json`，重新生成代码不覆盖自定义配置）。
  - **极速构建系统**：`CMake` + `Ninja`（替代传统 MinGW make，毫秒级增量编译，避免臃肿环境）。
  - **交叉编译核心**：`Arm GNU Toolchain`（`arm-none-eabi-gcc` 负责交叉编译与链接生成 `.elf`/`.bin`）。
  - **代码智能提示**：`clangd`（读取 `compile_commands.json`，通过 `--query-driver` 准确识别交叉编译器内置头文件，消灭假红波浪线）。
  - **烧录与调试调度**：`OpenOCD` + `Cortex-Debug`（配合 `DAP-Link` 硬件调试器，走 SWD 协议实现一键烧录与 F5 断点调试，并支持挂载 `.svd` 查看芯片外设寄存器）。

- **规范与核心配置文件**：
  - **路径铁律**：工具链安装路径、固件库目录及工程存放路径必须全英文且不含空格。
  - **核心工程配置**：
    - `.clangd`：配置语言服务器编译标志与驱动查询。
    - `.vscode/settings.json`：关联 `CMakePresets` 与 `clangd` 参数。
    - `.vscode/tasks.json`：绑定快捷键 `Ctrl + Shift + B`，提供「只编译」与「编译并烧录」任务。
    - `.vscode/launch.json`：配置 `F5` Cortex-Debug 启动参数、OpenOCD 接口脚本与目标芯片 `.cfg`，配置 `.svd` 寄存器视图。

- **日常快捷操作**：
  - `Ctrl + Shift + B`：选择「STM32: 只编译 (Build)」或「STM32: 编译并烧录 (Build & Flash)」。
  - `F5`：启动 GDB 断点调试，查看调用栈、变量及外设寄存器。

---

## 📂 建议仓库目录结构

```text
├── Hardware/          # 硬件设计与原理图资料 (Pinout, Schematic)
├── Docs/              # 学习笔记、芯片手册 (Datasheet, RM) 与 SVD 文件
├── Projects/          # 实践工程代码
│   ├── 01_Blink_LED/  # 入门点灯工程 (CMake + HAL)
│   └── ...            # 外设驱动与应用实践
├── .clangd            # 全局 / 根目录语言服务配置
├── .gitignore         # 忽略 build/ 目录及编译产物
└── README.md          # 学习记录总览
```

---

## 🎯 下阶段学习规划

- [ ] 掌握定时器 (TIM)、串口中断与 DMA 通信机制
- [ ] 引入 FreeRTOS 实时操作系统，实践模块化与任务调度
- [ ] 探索基于 BSP / Mode / App 的嵌入式分层架构与规范化驱动封装
