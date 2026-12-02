<INSTRUCTIONS>
## Skills

本项目内置了一组“项目级 skills”，存放在 `.claude/skills/`（本仓库下的目录）。

### Available skills
- add_product: 从 `project.json` 读取商品信息并生成金币商店 `contact_coins.dart`。（file: .claude/skills/add_product/SKILL.md）
- add-fonts: 检查 `pubspec.yaml` 中的自定义字体声明；如有则下载匹配的 `.ttf` 到声明路径，并执行 `flutter pub get`，失败时分析并修复后重试。（file: .claude/skills/add-fonts/SKILL.md）
- remove_bg: 使用 `rembg` 本地批量/单张去背景，输出到 `rembg/` 子目录。（file: .claude/skills/remove_bg/SKILL.md）
- merge_b: 合B任务编排工作流（按步骤脚本执行，含交互确认/串行执行两种模式）。（file: .claude/skills/merge_b/SKILL.md）
- update_project: 更新项目信息，先执行 `project.sh update` 再同步配置到 main 文件。（file: .claude/skills/update_project/SKILL.md）
- feedback_page: 在个人中心实现意见反馈页面，支持语音转文字输入功能。（file: .claude/skills/feedback_page/SKILL.md）
- clean_unused_deps: 检查并删除项目中未使用的 Flutter 第三方库依赖。（file: .claude/skills/clean_unused_deps/SKILL.md）
- agreement_page: 实现用户协议/隐私政策展示页面，支持 WebView 和自定义 UI 两种模板。（file: .claude/skills/agreement_page/SKILL.md）
- ai_iap_mvp: 生成“图片转文本 + AI 总结/问答 + 一次性内购解锁”的最小过审产品设计（含页面结构、IAP 文案、隐私与审核清单）。（file: .claude/skills/ai_iap_mvp/SKILL.md）
- redundant_code: 在指定目录内为类文件插入冗余变量/方法/代码块，保持逻辑不变并标记注释。（file: .claude/skills/redundant_code/SKILL.md）
- ui-ux-pro-max: UI/UX 设计智能辅助，支持页面设计、组件优化、可访问性审查、配色字体布局动效建议等。（file: .claude/skills/ui-ux-pro-max/SKILL.md）

### How to use skills
- Trigger rules：当用户在对话中点名 skill（例如 `$add_product` / `add_product`）或请求内容明确匹配该 skill 描述时，必须按对应 `SKILL.md` 流程执行。
- 发现多个可用 skill 时，选择最小集合覆盖需求；必要时按 `SKILL.md` 要求逐步向用户确认后再继续。
- 如果需要修改/新增 skill：在 `.claude/skills/<skill_name>/SKILL.md` 维护说明，并在本文件的 “Available skills” 中同步新增/更新条目。
</INSTRUCTIONS>
