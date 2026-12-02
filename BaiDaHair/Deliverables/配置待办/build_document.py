from pathlib import Path
from shutil import copy2
from PIL import Image
from docx import Document
from docx.shared import Inches, Pt, RGBColor
from docx.oxml import OxmlElement
from docx.oxml.ns import qn

ROOT = Path(__file__).resolve().parent
A = ROOT / 'assets'
copy2('/Users/xmiles/Desktop/Simulator Screenshot - iPhone 17 Pro - 2026-11-30 at 15.35.09.png', A / '试刘海.png')
copy2('/var/folders/8f/1xwyml356h9gcfpyqks3_hn00000gn/T/TemporaryItems/NSIRD_screencaptureui_pVDNuK/截屏2026-11-30 15.35.41.png', A / '首页Banner原图.png')
im = Image.open('/private/tmp/BaiDaHair-test-fixed.png')
im.crop((0, 1320, im.width, 2350)).save(A / '首页分类及模板.png')
im = Image.open(A / '作品页.png')
im.crop((0, 150, im.width, 1220)).save(A / '作品分类局部.png')

d = Document()
s = d.sections[0]
s.page_width, s.page_height = Inches(8.5), Inches(11)
s.top_margin = s.bottom_margin = Inches(.65)
s.left_margin = s.right_margin = Inches(.8)
s.header_distance = s.footer_distance = Inches(.28)
for name in ['Normal', 'Title', 'Heading 1', 'Heading 2', 'Caption']:
    st = d.styles[name]
    st.font.name = 'Hiragino Sans GB'
    st._element.get_or_add_rPr().rFonts.set(qn('w:eastAsia'), 'Hiragino Sans GB')
    st.font.color.rgb = RGBColor(0, 0, 0)
normal = d.styles['Normal']
normal.font.size = Pt(11)
normal.paragraph_format.space_after = Pt(5)
normal.paragraph_format.line_spacing = 1.05
d.styles['Title'].font.size = Pt(23)
d.styles['Heading 1'].font.size = Pt(17)
d.styles['Heading 2'].font.size = Pt(12)
for name in ['Heading 1', 'Heading 2']:
    d.styles[name].paragraph_format.space_before = Pt(9)
    d.styles[name].paragraph_format.space_after = Pt(5)
d.styles['Caption'].font.size = Pt(9)
d.styles['Caption'].paragraph_format.space_after = Pt(8)
hp = s.header.paragraphs[0]
hp.text = '百搭发型  产品配置与接入待办'
hp.style = d.styles['Caption']
fp = s.footer.paragraphs[0]
fp.alignment = 2
fp.add_run('2026年11月30日  ·  测试版本  ·  ')
fld = OxmlElement('w:fldSimple'); fld.set(qn('w:instr'), 'PAGE'); fp._p.append(fld)
for r in fp.runs: r.font.size = Pt(9)

def p(t, bold=False):
    x = d.add_paragraph()
    x.add_run(t).bold = bold
    return x
def h(t): d.add_heading(t, level=2)
def page(t):
    x = d.add_heading(t, level=1)
    x.paragraph_format.page_break_before = True
def pic(name, width, caption):
    x=d.add_paragraph(); x.alignment=1
    x.paragraph_format.space_after=Pt(3)
    x.add_run().add_picture(str(A / name), width=Inches(width))
    x=d.add_paragraph(caption, 'Caption'); x.alignment=1
def endpoint(t):
    x=p(t)
    for r in x.runs: r.font.size=Pt(9)
    x.paragraph_format.space_after=Pt(5)

d.add_paragraph('百搭发型配置与接入待办', 'Title')
p('供产品配置与研发联调使用  2026年11月30日', True)
p('首页分类与模板已经在测试环境正常下发。接下来需要补齐试刘海内容、首页 Banner 运营方案和订阅视频，并确认作品分类是否需要服务端管理。以下按当前代码与页面实测整理，分别标明产品需配置什么、客户端还需接什么，避免配置后仍无法显示。')
p('测试产品号：133059    测试包名：com.convenpcast.test.degen')
p('模板业务环境：https://testhuyitool.jidiandian.cn。会员与商品配置目前仍通过 SDK 网关 https://app.yingximanman.com 获取，需确认其下发的数据是否对应本次测试配置。')
pic('首页分类及模板.png', 4.55, '图1  首页已显示接口分类及模板  2026年11月30日15时33分实测')
h('当前已确认')
p('首页 type=6 返回：推荐🔥 id=30、女生 id=27、男生 id=28、复古 id=29。客户端先取分类，再以分类 id 请求分页模板。此前空列表由请求环境与路径错误导致，现已修复。')
p('当前推荐分类里出现了新年猫咪模板。请产品检查该模板是否应关联到百搭发型；截图仅说明实际返回内容，不代表发型模板内容验收已完成。')

page('一 试刘海分类与模板')
pic('试刘海.png', 1.95, '图2  用户提供的试刘海页面  当前分类与图片仍为本地示例')
h('现状')
p('试刘海页使用本地“精选、短发、中长发、长发、卷发”和示例图，尚未调用远程分类及分页接口。用户反馈该入口的后台内容尚未配置；仅凭此页面无法判断后台实际配置是否存在。')
h('产品需要提供')
p('请确认试刘海如何从 type=6 的模板中区分：独立 categoryId、某个标签，或独立的分组规则；提供真实分类 ID、分类名称、排序及对应的刘海模板。type=6 已确定用于当前首页，请勿自行另编 type 值。')
h('接入与验收')
endpoint('POST /tool-wallpaper-service/api/ai/craft/new/enc/template/category')
endpoint('POST /tool-wallpaper-service/api/ai/craft/new/enc/template/page')
p('研发需将试刘海页接到确认后的分类映射，再按 categoryId 加载模板。模板需包含可用封面、templateId 和图片创作参数。验收：配置后显示真实分类与图片，选中刘海模板可上传照片并完成生成。仅后台配置不能让当前本地页面自动切换。')

page('二 首页 Banner 图片与跳转')
pic('首页Banner原图.png', 5.1, '图3  用户提供的首页 Banner 截图  当前是本地素材组合')
h('现状')
p('首页 Banner 的人物、标题和按钮由客户端本地素材与布局组合；第二张为黄色渐变占位。当前未接入 Banner 下发接口，“立即体验”仍打开本地示例发型。')
h('产品需要提供')
p('请确认采用固定素材还是后台运营下发。固定方案请提供最终图片与点击目标；动态方案请提供 Banner 列表、图片 HTTPS URL、排序、上下线状态、点击动作及目标分类 ID 或模板 ID。请明确第二张 Banner 是补图还是删除。')
h('接口与研发待办')
p('当前工程没有已使用的 Banner 接口或 serviceCode，不能把模板分类接口当作 Banner 配置接口。请后台提供现有 Banner 接口及字段；若采用通用行为配置接口，也需先确认具体 serviceCode 和返回结构，研发再接入。')
p('当前可见主 Banner 设计区域约为 320×210 pt，宽高比约1.52∶1。请设计按展示与裁剪方案输出素材，并保留文字安全区；该尺寸是当前页面参考，不是后台字段约束。')
h('验收')
p('图片显示完整，第二张内容明确，点击后进入配置指定的分类或模板；调整后台顺序后，客户端按新顺序展示。')

page('三 订阅页视频与商品组')
pic('订阅页.png', 1.65, '图4  本次模拟器补截的订阅权益页  视频暂不可用')
h('当前接口及字段')
endpoint('POST /tool-flow-service/api/payMember/ios/queryIosCommodityInfo/v2')
p('视频来自 SDK 会员商品配置：commodityGroupDtoList → 对应 groupType 的商品组 → memberIosStyleDto → pageMaterialUrl。App 将该字段作为视频地址播放，目前仅接受有效 HTTPS 地址。')
h('产品需要配置并回传')
p('权益介绍页优先读取 groupType=newUserGroup；不存在时回退到返回的第一个商品组。正式选择套餐页读取 groupType=defaultGroup。请确认实际组名及两处页面应使用的视频，在对应样式配置 pageMaterialUrl；如共用同一视频，请两组均确认。')
p('请提供可直接播放的视频 HTTPS URL，建议兼容 iOS 的 MP4 文件，避免使用网页地址或登录后才能访问的链接。还需核对商品组的订阅商品与 App Store 商品 ID；实际价格由 StoreKit 返回，后台文案无法替代苹果商品配置。')
h('验收与限制')
p('权益页和套餐页均可自动静音循环播放；真机确认可播后再验收。当前截图只确认未获得可用视频，尚不能据此断定是未配置、组名不匹配还是会员配置环境不一致。请后台回传实际下发字段值供联调。')

page('四 作品分类与分类 ID 的区别')
pic('作品分类局部.png', 3.65, '图5  本次模拟器补截的作品分类区域  图片包含 Debug 示例作品')
h('作品页现在用什么接口')
p('当前没有作品分类接口，也没有服务端数字分类 ID。页面按本地 HairFunction 筛选本地保存的作品，作品和照片索引保存在应用沙盒的 archive.json 中。')
p('本地功能值对应：style＝换发型，bangs＝刘海，volume＝长头发，color＝发色，compare＝对比，card＝发型卡；“全部”表示不筛选。它们是客户端字符串枚举，与模板 categoryId 30、27、28、29 不同。')
h('产品需要确认')
p('如果作品只需按制作功能筛选，无需后台配置这些 ID。若希望分类名称、顺序、分类或作品列表由后台管理，请提供作品分类及作品列表接口、ID 与功能映射规则，并明确是否需要跨设备同步；当前尚未实现这些服务端能力。')
h('不要混用的三个标识')
p('分类接口返回的 id 用作模板分页请求的 categoryId；模板中的 templateId 用于图片创作；作品中的 function 用于本地筛选。作品 styleID 记录所用发型的本地标识，不能直接当作服务端分类 ID。')
p('本次作品截图包含 Debug 自动载入的示例数据。正式验收应使用真实生成作品，验证生成、重启后保留和分类筛选；示例作品不能作为服务端生成成功的证据。')

page('五 配置回传与联调清单')
h('请产品和后台一次回传这些信息')
for t in [
    '试刘海：确认仍归属 type=6 的哪一组分类或标签规则，回传 categoryId、名称、排序，以及可用模板 ID 和封面。若需要独立 type，请由后台明确给出，不自行推定。',
    'Banner：确定固定图或动态下发；回传最终素材、第二张处理方式、点击目标。动态方案还需提供接口、字段与配置键。',
    '订阅视频：回传 newUserGroup 与 defaultGroup 的实际配置、pageMaterialUrl 值和视频素材；确认会员配置网关与测试后台的数据对应关系。',
    '作品：确认保留本地功能分类，还是需要远程分类与云端作品；远程方案请提供接口和 ID 映射。',
    '首页内容：检查 type=6 各分类关联的模板，移除不属于发型业务的内容；模板需有有效图片、templateId 和当前客户端支持的 sourceType。'
]: p('□ ' + t)
h('研发接入与联调仍需完成')
p('试刘海列表与 Banner 下发尚未接入。图片创作接口已接，但新环境下“上传照片 → 提交任务 → 查询结果 → 显示并保存作品”的完整成功链路仍需真机会员联调；此前的会员与上传失败记录不能视为已完成验收。')
endpoint('图片创作 POST /tool-wallpaper-service/api/ai/craft/common/enc/img/create')
endpoint('结果查询 /tool-wallpaper-service/api/ai/craft/common/pic/comp/v2')
p('换发色与长头发目前在没有服务端模板时使用客户端提示词提交；后台是否支持该方式需联调确认。若必须传 templateId，请产品提供对应模板映射。动态视频生成尚非真实视频服务链路，需要另行确认接口与实现。')
p('隐私政策与用户协议当前按测试要求使用百度链接，发布前需替换为正式内容。周会员、年会员需验证实际商品、订阅周期、价格、购买和恢复购买。以上是发布前补充检查，不应只靠页面能显示就判定完成。')
h('配置完成后的验收顺序')
p('先在测试包确认分类与素材下发，再确认入口跳转；随后使用已配置会员的真机生成一张真实结果，检查作品保存与分类；最后检查两处订阅视频、商品价格和协议链接。')

d.core_properties.title = '百搭发型配置与接入待办'
d.core_properties.subject = '产品配置及客户端接口接入清单'
d.core_properties.author = '百搭发型项目'
for node in d.styles.element.xpath('.//w:pBdr'):
    node.getparent().remove(node)
for node in d.element.xpath('.//w:pBdr'):
    node.getparent().remove(node)
d.save(ROOT / '百搭发型配置与接入待办.docx')
print(ROOT / '百搭发型配置与接入待办.docx')
