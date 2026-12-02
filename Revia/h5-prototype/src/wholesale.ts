export type Product = { id:string; title:string; subtitle:string; image:string; category:string; shop:string; location:string; unit:string; moq:number; step:number; stock:number; retail:number; tiers:{min:number;price:number}[]; variants:string[]; tags:string[]; description:string };
export type CartLine={key:string;productId:string;variant:string;qty:number;checked:boolean};
export type OrderLine={product:Product;variant:string;qty:number;price:number};
export type Order={id:string;lines:OrderLine[];subtotal:number;shipping:number;discount:number;total:number;status:string;time:number;address:string;remark?:string};
export const products:Product[]=[
{id:'cup',title:'高颜值吸管玻璃杯 450ml',subtitle:'三色可混批 · 独立盒装',image:'/images/purple-cups.jpg',category:'家居日用',shop:'一禾日用商行',location:'国际商贸城四区',unit:'只',moq:10,step:1,stock:5000,retail:1990,tiers:[{min:10,price:680},{min:50,price:580},{min:200,price:480}],variants:['奶油黄','鼠尾草绿','落日橙'],tags:['10只起批','颜色混批'],description:'日常喝水也要有一点好心情。450ml 玻璃杯配吸管与防尘杯盖，适合生活杂货店、礼品店选品。\n\n同款不同颜色可合并数量，按所选总量享受阶梯价。每只独立纸盒包装。所有货源、价格与库存均为原型演示数据。'},
{id:'clip',title:'奶油色磨砂鲨鱼夹',subtitle:'六色混批 · 日常百搭',image:'/images/purple-clips.jpg',category:'饰品配件',shop:'拾色饰品商行',location:'国际商贸城一区',unit:'个',moq:20,step:1,stock:8000,retail:990,tiers:[{min:20,price:150},{min:100,price:120},{min:500,price:88}],variants:['奶油白','焦糖棕','浅杏色'],tags:['20个起批','小店好卖'],description:'低饱和奶油配色，磨砂质感，适合日常盘发。颜色可混批，同款累计数量达到下一档自动享受对应批发价。\n\n原型中商品图、店铺和价格均为示例，不代表实际供应承诺。'},
{id:'bag',title:'水果刺绣帆布手提袋',subtitle:'轻便耐用 · 三款可选',image:'/images/purple-bags.jpg',category:'箱包布艺',shop:'一禾日用商行',location:'国际商贸城四区',unit:'个',moq:5,step:1,stock:3000,retail:1590,tiers:[{min:5,price:390},{min:30,price:320},{min:100,price:260}],variants:['奶油白','浅柠檬黄','淡绿色'],tags:['5个起批','支持混批'],description:'日常出门刚刚好的轻便帆布袋，水果刺绣点缀。适合生活方式小店和礼品选品。三种款式可合并起批，数量越多，单价越低。'},
{id:'clip-mini',title:'小号奶油发夹 · 随手搭配',subtitle:'轻巧小件 · 新手试卖',image:'/images/purple-clips.jpg',category:'饰品配件',shop:'拾色饰品商行',location:'国际商贸城一区',unit:'个',moq:10,step:1,stock:6000,retail:590,tiers:[{min:10,price:98},{min:100,price:78},{min:500,price:58}],variants:['米白混色','奶茶混色'],tags:['1元好货','10个起批'],description:'小尺寸发夹，适合日常搭配与低预算试卖。示例商品，颜色按所选混色组合装配。'},
{id:'bag-gift',title:'小清新帆布伴手礼袋',subtitle:'礼品打包 · 小单也能拿',image:'/images/purple-bags.jpg',category:'礼品包装',shop:'一禾日用商行',location:'国际商贸城四区',unit:'个',moq:5,step:1,stock:3000,retail:1290,tiers:[{min:5,price:290},{min:50,price:230},{min:200,price:180}],variants:['浅黄款','米白款'],tags:['5个起批','礼品选品'],description:'轻便伴手礼包装袋，适合活动礼品和日常礼物。为原型展示的示例款式，实际材质、尺寸需与供货商确认。'},
{id:'cup-mini',title:'彩盖随行杯 · 小店补货款',subtitle:'独立盒装 · 多色任选',image:'/images/purple-cups.jpg',category:'家居日用',shop:'一禾日用商行',location:'国际商贸城四区',unit:'只',moq:10,step:1,stock:2000,retail:1590,tiers:[{min:10,price:490},{min:50,price:420},{min:200,price:350}],variants:['浅橙色','淡绿色'],tags:['5元以内','10只起批'],description:'小批量补货用的随行杯示例。支持同款混色，运费以结算页展示为准。'}
];
export const categories=['全部','家居日用','饰品配件','箱包布艺','礼品包装'];
export const byId=(id:string)=>products.find(p=>p.id===id)!;
export const priceFor=(p:Product,qty:number)=>[...p.tiers].reverse().find(t=>qty>=t.min)?.price??p.tiers[0].price;
export const yuan=(cents:number)=>(cents/100).toLocaleString('zh-CN',{minimumFractionDigits:2,maximumFractionDigits:2});
export function quote(lines:CartLine[],coupon:boolean){
 const chosen=lines.filter(l=>l.checked);
 const rows:OrderLine[]=chosen.map(l=>{const p=byId(l.productId);const qty=chosen.filter(r=>r.productId===p.id).reduce((n,r)=>n+r.qty,0);return {product:p,variant:l.variant,qty:l.qty,price:priceFor(p,qty)}});
 const subtotal=rows.reduce((s,r)=>s+r.qty*r.price,0);
 const shops=Array.from(new Set(rows.map(r=>r.product.shop)));
 const shipping=shops.reduce((s,shop)=>s+(rows.filter(r=>r.product.shop===shop).reduce((v,r)=>v+r.price*r.qty,0)>=19900?0:800),0);
 const discount=coupon&&subtotal>=10000?1000:0;
 const retail=rows.reduce((s,r)=>s+r.product.retail*r.qty,0);
 return {rows,subtotal,shipping,discount,total:subtotal+shipping-discount,savings:retail-subtotal+discount,qty:rows.reduce((s,r)=>s+r.qty,0),shops};
}
