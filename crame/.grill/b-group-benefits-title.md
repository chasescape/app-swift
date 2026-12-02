# Grill: B 组权益标题
Date: 2026-11-09

## Intent
B 组订阅权益卡的标题固定为「一键制作精美AI视频」，不再用下发权益的第一条当标题。全部权益都列出来，卡片高度随条数增减。

## Constraints
额外描述仍单独显示在顶部，不放回权益列表。标题文案用设计稿和现有默认值「一键制作精美AI视频」。

## Key decisions
- Decision: 标题写死为「✨一键制作精美AI视频」。Reason: 用户说的「一键制作 xxx」和当前设计稿、截图都是这一句。Alternative considered: 继续用权益里带 `-` 的第一条做标题。
- Decision: 原来被当成标题的那条权益仍显示在列表里。Reason: 用户要求权益全部显示。
- Decision: 去掉 172 的最小高度，背景图铺满卡片内容高度。Reason: 条数变少时卡片要能缩小，变多时要能撑开。

## Surfaced assumptions
「xxx」是对设计稿标题后半句的省略，不是要改成别的文案。额外描述字段不属于权益列表。

## Out of scope
A 组权益样式、额外描述透明度、付费页。
