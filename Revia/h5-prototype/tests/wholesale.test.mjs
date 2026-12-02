import test from 'node:test';
import assert from 'node:assert/strict';
import { quote, priceFor, byId } from '../src/wholesale.ts';
const line=(productId,variant,qty,checked=true)=>({key:productId+variant,productId,variant,qty,checked});
test('mixed cup colors combine into the 50-piece tier and qualify for shipping',()=>{
 const q=quote([line('cup','黄',30),line('cup','绿',20)],false);
 assert.deepEqual(q.rows.map(r=>r.price),[580,580]);assert.equal(q.subtotal,29000);assert.equal(q.shipping,0);assert.equal(q.total,29000);
});
test('unselected rows do not qualify the remaining rows for tier pricing or free shipping',()=>{
 const q=quote([line('cup','黄',50,false),line('cup','绿',10)],false);
 assert.equal(q.rows.length,1);assert.equal(q.rows[0].price,680);assert.equal(q.subtotal,6800);assert.equal(q.shipping,800);assert.equal(q.total,7600);
});
test('freight is counted once per supplier, with separate supplier thresholds',()=>{
 const q=quote([line('cup','黄',50),line('clip','奶油白',20)],false);
 assert.equal(q.subtotal,32000);assert.equal(q.shipping,800);assert.equal(q.total,32800);
});
test('coupon deducts ten yuan only above the goods subtotal threshold',()=>{
 assert.equal(quote([line('cup','黄',10)],true).discount,0);
 const q=quote([line('cup','黄',60)],true);assert.equal(q.subtotal,34800);assert.equal(q.discount,1000);assert.equal(q.total,33800);
});
test('tier boundaries and an empty cart keep integer-cent totals',()=>{
 assert.equal(priceFor(byId('cup'),49),680);assert.equal(priceFor(byId('cup'),50),580);assert.equal(priceFor(byId('cup'),200),480);
 assert.equal(quote([],true).total,0);assert.equal(quote([],true).shipping,0);
});
