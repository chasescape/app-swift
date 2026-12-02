# UIKit 视觉与交互复查

结果：通过本次 iPhone 原型还原检查。

## 视觉依据

最新 H5 的紫色风格与精简后的消息、个人页为视觉依据。对应参考截图为 `h5-prototype/qa/purple/home.png`、`detail.png` 和 `h5-prototype/qa/refinement/messages.png`、`profile.png`。页面数据数量不同，因为原生数据源独立且使用实际模拟交易结果，不人为伪造 H5 的历史订单。

## 发现与修正

1. 初次规格弹层按局部高度缩放，使文字和按钮过小。改为从当前 UIWindow 取得完整设计尺寸，规格 Sheet 初始展开到 large；修正后 `sku-window.png` 已检查。
2. 第二个模拟器窗口初次挂载时，商品列宽与实际 CollectionView 宽度不一致，导致16e退回单列。改为按实际列表宽度计算两列，并在窗口挂载后重新应用适配。修正后的 `home-16e-window.png` 显示两列正常。

## 可见结果

- 字体：系统字体、清楚的主次层级，消息和个人页移除多余眉题与宣传标题。保留 UIFontMetrics 字体缩放。
- 间距：使用同一套 393×852 适配工具，主要区域、卡片留白、胶囊导航均按 H5 构图实现。
- 颜色：紫色 #8B72E8、浅紫 #F2EEFF、深色正文/实际价格 #272338、白色卡片。
- 图片：直接复用 H5 原商品图，商品图片保持比例，未拉伸。
- 图标和文案：采购、配送、地址、优惠、收藏与帮助采用不同 SF Symbols；复制批发字段与演示说明。系统导航、状态栏和键盘保留原生行为。

## 操作验证

17 Pro：商品详情、50只档位、加购、进货单 ¥290/运费0、结算、提交模拟订单、模拟付款、发货、确认收货、联系供货商、快捷消息、文字消息、软件键盘，以及订单完成后消息和个人统计自动同步。

16e：修复后的首页双列和个人页内容/底部安全区域。未清空用户在16e后续自行操作产生的数据。

构建：Xcode 26.1 / iOS Simulator 构建成功。业务检查脚本16项通过。当前机器无iOS15运行时，因此没有宣称iOS15实机验证。

## 证据

`home-window.png`、`detail-window.png`、`sku-window.png`、`cart-window.png`、`checkout-window.png`、`messages-window.png`、`profile-window.png`、`chat-keyboard-window.png`、`home-16e-window.png`、`profile-16e-window.png`。

`comparison.jpg` 将 H5 消息、个人页与原生实际截图放在一起复查；原生窗口截图仅做屏幕裁切与统一尺寸展示，未重绘内容。`preview.jpg` 为原生页面预览汇总。

没有仍阻塞这次还原的布局问题。后续可以进一步完善极端 Dynamic Type、iPad 排版与真实接口，这些未包含在此次 iPhone 原型的验证范围。
