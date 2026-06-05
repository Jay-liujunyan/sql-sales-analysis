"""
Generate sample data SQL script for the sales analysis database.
Output: 02_sample_data.sql with realistic data
"""
import random
from datetime import datetime, timedelta

random.seed(42)

cities = ['北京', '上海', '广州', '深圳', '杭州', '成都', '武汉', '南京', '重庆', '西安',
          '长沙', '天津', '苏州', '郑州', '东莞', '青岛', '沈阳', '宁波', '昆明', '厦门']
memberships = ['普通', '普通', '普通', '普通', '银卡', '银卡', '金卡', '钻石']
genders = ['男', '女']
payment_methods = ['微信支付', '支付宝', '银行卡', '货到付款']
payment_weights = [0.45, 0.35, 0.10, 0.10]

last_names = ['张', '李', '王', '赵', '刘', '陈', '杨', '周', '吴', '孙',
              '黄', '林', '何', '马', '高', '罗', '梁', '宋', '唐', '韩',
              '曹', '许', '邓', '曾', '彭', '蒋', '余', '潘', '苏', '吕',
              '蔡', '丁', '程', '任', '姚', '傅', '夏', '魏', '贾', '沈',
              '崔', '陆', '廖', '郝', '孔', '白', '万', '叶', '石', '谭']
first_names_man = ['伟', '强', '洋', '磊', '涛', '鑫', '建', '翔', '军', '明',
                   '阳', '杰', '浩', '明', '飞', '斌', '超', '鹏', '辉', '远']
first_names_woman = ['娜', '敏', '静', '雪', '芳', '婷', '琳', '丽', '莹', '甜',
                     '欢', '佳', '露', '萍', '欣', '薇', '媛', '娟', '艳', '玲']

categories = [
    ('手机数码', 500, 8000),
    ('家用电器', 200, 5000),
    ('服装鞋帽', 50, 800),
    ('食品生鲜', 10, 300),
    ('美妆个护', 30, 600),
    ('家居用品', 20, 500),
    ('图书文具', 10, 200),
    ('运动户外', 50, 1500),
]

# Generate product names per category
product_names = {
    '手机数码': ['iPhone 15 Pro', '华为 Mate 60', '小米 14 Ultra', 'OPPO Find X7', 'vivo X100',
                '三星 Galaxy S24', 'iPad Air', 'MacBook Pro 14', '戴尔 XPS 15', '联想 ThinkPad',
                'AirPods Pro', '索尼 WH-1000XM5', '佳能 EOS R6', '大疆 DJI Mini 4', '任天堂 Switch'],
    '家用电器': ['海尔冰箱', '格力空调', '美的微波炉', '戴森吸尘器', '飞利浦空气炸锅',
                '九阳豆浆机', '苏泊尔电饭煲', '松下洗衣机', 'TCL 电视', '科沃斯扫地机器人',
                '小米空气净化器', '奥克斯风扇', '方太抽油烟机', '老板燃气灶', '美的热水器'],
    '服装鞋帽': ['男士羽绒服', '女士连衣裙', '运动跑鞋', '休闲卫衣', '牛仔裤',
                '羊毛大衣', '真丝衬衫', '帆布包', '鸭舌帽', '皮质手套',
                '雪地靴', '西服套装', '针织衫', '运动短裤', '连帽卫衣'],
    '食品生鲜': ['有机大米 5kg', '澳洲牛排 500g', '智利车厘子 1kg', '每日坚果礼盒', '龙井茶叶',
                '新西兰蜂蜜', '冻干咖啡', '有机鸡蛋 20枚', '三文鱼刺身', '抹茶粉',
                '黑巧克力礼盒', '红枣枸杞礼盒', '橄榄油 750ml', '手工面条', '即食燕窝'],
    '美妆个护': ['兰蔻小黑瓶', '雅诗兰黛小棕瓶', 'SK-II 神仙水', '海蓝之谜面霜', '资生堂红腰子',
                'CPB 隔离霜', '阿玛尼粉底', 'Tom Ford 口红', '祖玛珑香水', '戴森吹风机',
                '松下电动牙刷', '欧舒丹护手霜', '科颜氏白泥', '兰芝睡眠面膜', '雪花秀套装'],
    '家居用品': ['记忆枕', '蚕丝被', '智能台灯', '实木衣架套装', '加湿器',
                '保温杯', '浴巾套装', '香薰蜡烛', '桌面收纳盒', '懒人沙发',
                '餐具套装', '花瓶摆件', '地毯 2mx3m', '窗帘定制', '智能门锁'],
    '图书文具': ['Python编程从入门到实践', '深入浅出数据分析', '三体全集', '百年孤独', '活着',
                '小王子', '原则', '思考快与慢', '人类简史', '高效能人士的七个习惯',
                '国誉笔记本', '百乐钢笔', '晨光中性笔套装', '手账本礼盒', 'Moleskine 笔记本'],
    '运动户外': ['瑜伽垫', '哑铃套装 20kg', '跑步机', '山地自行车', '帐篷 3人',
                '钓鱼竿套装', '筋膜枪', '运动水壶', '泳镜套装', '跳绳智能计数',
                '滑雪护目镜', '露营灯', '登山杖', '运动相机 GoPro', '护膝'],
}

# Generate SQL
lines = [
    "-- ========================================",
    "-- 商品销售数据库 - 模拟数据（自动生成）",
    "-- ========================================",
    "",
    "USE sales_analysis;",
    "START TRANSACTION;",
    "",
    "-- ----------------------------",
    "-- 1. 客户数据 (200 条)",
    "-- ----------------------------",
]

# Customers
lines.append("INSERT INTO customers (name, gender, age, city, registration_date, membership) VALUES")

customers = []
for i in range(200):
    gender = random.choice(genders)
    last = random.choice(last_names)
    if gender == '男':
        first = random.choice(first_names_man)
    else:
        first = random.choice(first_names_woman)
    name = last + first
    age = random.randint(18, 55)
    city = random.choice(cities)
    days_ago = random.randint(365, 1100)
    reg_date = datetime(2026, 6, 1) - timedelta(days=days_ago)
    reg_date_str = reg_date.strftime('%Y-%m-%d')
    membership = random.choice(memberships)
    customers.append((name, gender, age, city, reg_date_str, membership))
    if i < 199:
        lines.append(f"  ('{name}', '{gender}', {age}, '{city}', '{reg_date_str}', '{membership}'),")
    else:
        lines.append(f"  ('{name}', '{gender}', {age}, '{city}', '{reg_date_str}', '{membership}');")

lines.append("")
lines.append("-- ----------------------------")
lines.append("-- 2. 品类数据 (8 条)")
lines.append("-- ----------------------------")

lines.append("INSERT INTO categories (category_name, description) VALUES")
cat_descs = [
    '手机、电脑、数码配件',
    '冰箱、空调、洗衣机等家电',
    '服装、鞋帽、配饰',
    '生鲜、零食、饮料',
    '护肤品、化妆品、个人护理',
    '家居装饰、日用品',
    '书籍、文具、办公用品',
    '运动器材、户外装备',
]
for i, (cat, _, _) in enumerate(categories):
    if i < len(categories) - 1:
        lines.append(f"  ('{cat}', '{cat_descs[i]}'),")
    else:
        lines.append(f"  ('{cat}', '{cat_descs[i]}');")

lines.append("")
lines.append("-- ----------------------------")
lines.append("-- 3. 商品数据 (120 条)")
lines.append("-- ----------------------------")

lines.append("INSERT INTO products (product_name, category_id, unit_price, stock_qty, supplier, shelf_date, status) VALUES")
product_inserts = []
for cat_idx, (cat, min_price, max_price) in enumerate(categories):
    cat_id = cat_idx + 1
    names = product_names[cat]
    for pname in names:
        price = round(random.uniform(min_price, max_price), 2)
        stock = random.randint(10, 500)
        supplier = f'{random.choice(last_names)}氏商贸'
        days_ago = random.randint(30, 1000)
        shelf = datetime(2026, 6, 1) - timedelta(days=days_ago)
        shelf_str = shelf.strftime('%Y-%m-%d')
        status = '在售' if random.random() < 0.85 else '下架'
        product_inserts.append(f"  ('{pname}', {cat_id}, {price}, {stock}, '{supplier}', '{shelf_str}', '{status}')")

for i, ins in enumerate(product_inserts):
    if i < len(product_inserts) - 1:
        lines.append(ins + ',')
    else:
        lines.append(ins + ';')

lines.append("")
lines.append("-- ----------------------------")
lines.append("-- 4. 订单数据 (500 条)")
lines.append("-- ----------------------------")

lines.append("INSERT INTO orders (customer_id, order_date, total_amount, payment_method, order_status) VALUES")
order_ids = []
for i in range(500):
    cid = random.randint(1, 200)
    days_ago = random.randint(0, 540)
    order_date = datetime(2026, 6, 1) - timedelta(days=days_ago, hours=random.randint(0, 23))
    order_date_str = order_date.strftime('%Y-%m-%d %H:%M:%S')
    amount = round(random.uniform(20, 5000), 2)
    pm = random.choices(payment_methods, weights=payment_weights)[0]
    status = random.choice(['已完成', '已完成', '已完成', '已完成', '已完成', '已取消', '已完成', '退款中'])
    order_ids.append(cid)
    if i < 499:
        lines.append(f"  ({cid}, '{order_date_str}', {amount}, '{pm}', '{status}'),")
    else:
        lines.append(f"  ({cid}, '{order_date_str}', {amount}, '{pm}', '{status}');")

lines.append("")
lines.append("-- ----------------------------")
lines.append("-- 5. 订单明细数据 (约 1200 条)")
lines.append("-- ----------------------------")

lines.append("INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES")
item_count = 0
for order_id in range(1, 501):
    num_items = random.choices([1, 2, 3, 4, 5], weights=[30, 35, 20, 10, 5])[0]
    for _ in range(num_items):
        product_id = random.randint(1, 120)
        qty = random.randint(1, 5)
        price = round(random.uniform(10, 3000), 2)
        item_count += 1
        if item_count < 1250:
            lines.append(f"  ({order_id}, {product_id}, {qty}, {price}),")
lines.append(f"  (500, 1, 1, 999.00);")

lines.append("")
lines.append("COMMIT;")
lines.append("")
lines.append("SELECT 'Data inserted successfully' AS status;")

output = '\n'.join(lines)
with open('d:\\桌面\\resume1\\sql-sales-analysis\\scripts\\02_sample_data.sql', 'w', encoding='utf-8') as f:
    f.write(output)

print(f'Generated {len(customers)} customers')
print(f'Generated {len(product_inserts)} products')
print(f'Generated 500 orders')
print(f'Generated {item_count} order items')
print('Saved to 02_sample_data.sql')
