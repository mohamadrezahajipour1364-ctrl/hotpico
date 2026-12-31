import 'package:flutter/material.dart';

void main() => runApp(const HotpicoApp());

const red = Color(0xFFD83A24);
const names = ['پیتزا پپرونی', 'پیتزا مخصوص هات پیکو', 'پیتزا مرغ و قارچ', 'پیتزا سبزیجات'];
const descriptions = ['پپرونی، پنیر موزارلا و سس مخصوص', 'ترکیب ویژه گوشت، قارچ و پنیر', 'مرغ مزه‌دار، قارچ تازه و پنیر', 'ذرت، زیتون، فلفل دلمه و قارچ'];
const prices = [245000, 285000, 265000, 215000];
String money(int n) => n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');

class HotpicoApp extends StatelessWidget {
  const HotpicoApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false, title: 'هات پیکو',
    theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: red), scaffoldBackgroundColor: const Color(0xFFFFF8F1)),
    home: const Directionality(textDirection: TextDirection.rtl, child: CustomerHome()),
  );
}

class CustomerHome extends StatefulWidget {
  const CustomerHome({super.key});
  @override
  State<CustomerHome> createState() => _CustomerHomeState();
}

class _CustomerHomeState extends State<CustomerHome> {
  final Map<int, int> cart = {};
  int page = 0;
  int get total => cart.entries.fold<int>(0, (sum, e) => sum + prices[e.key] * e.value);

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('هات پیکو 🍕', style: TextStyle(fontWeight: FontWeight.w900)),
      actions: [IconButton(onPressed: tracking, icon: const Icon(Icons.receipt_long), tooltip: 'پیگیری سفارش')]),
    body: page == 0 ? menu() : basket(),
    bottomNavigationBar: NavigationBar(selectedIndex: page, onDestinationSelected: (v) => setState(() => page = v),
      destinations: [const NavigationDestination(icon: Icon(Icons.home_outlined), label: 'منو'),
        NavigationDestination(icon: Badge(isLabelVisible: cart.isNotEmpty, label: Text('${cart.values.fold<int>(0, (a, b) => a + b)}'), child: const Icon(Icons.shopping_bag_outlined)), label: 'سبد خرید')]),
  );

  Widget menu() => ListView(padding: const EdgeInsets.all(16), children: [
    Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), gradient: const LinearGradient(colors: [red, Color(0xFF8F2118)])),
      child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('پیتزای داغ، حال خوب!', style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.bold)),
        Text('طعم محبوبت رو انتخاب کن 🍕', style: TextStyle(color: Colors.white70)),
        Align(alignment: Alignment.centerLeft, child: Icon(Icons.local_pizza, size: 65, color: Colors.white)),
      ])),
    const SizedBox(height: 20), const Text('منوی هات پیکو', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
    const SizedBox(height: 10),
    ...List.generate(names.length, (i) => Card(color: Colors.white, elevation: 0, child: ListTile(
      leading: const CircleAvatar(backgroundColor: Color(0xFFFFE6DF), child: Icon(Icons.local_pizza, color: red)),
      title: Text(names[i], style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text('${descriptions[i]}\n${money(prices[i])} تومان'), isThreeLine: true,
      trailing: IconButton.filled(onPressed: () => setState(() => cart[i] = (cart[i] ?? 0) + 1), icon: const Icon(Icons.add)),
    ))),
  ]);

  Widget basket() => ListView(padding: const EdgeInsets.all(16), children: [
    const Text('سبد خرید', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
    if (cart.isEmpty) const Padding(padding: EdgeInsets.all(30), child: Text('سبد خرید خالی است')),
    ...cart.entries.map((e) => ListTile(title: Text(names[e.key]), subtitle: Text('${e.value} عدد'),
      trailing: Text('${money(prices[e.key] * e.value)} تومان'))),
    if (cart.isNotEmpty) ...[const Divider(), Text('جمع کل: ${money(total)} تومان', style: const TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 12), FilledButton(onPressed: checkout, child: const Text('ادامه ثبت سفارش'))],
  ]);

  void checkout() => Navigator.push(context, MaterialPageRoute(builder: (_) => CheckoutPage(total: total)));

  void tracking() {
    final code = TextEditingController();
    final phone = TextEditingController();
    showDialog(context: context, builder: (_) => AlertDialog(title: const Text('پیگیری سفارش'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: code, decoration: const InputDecoration(labelText: 'کد پیگیری')),
        TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'شماره موبایل')),
      ]),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('بستن'))]));
  }
}

class CheckoutPage extends StatefulWidget {
  final int total;
  const CheckoutPage({super.key, required this.total});
  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final name = TextEditingController(), phone = TextEditingController(), address = TextEditingController();
  String receive = 'پیک', payment = 'کارت‌به‌کارت';
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('ثبت سفارش')),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      TextField(controller: name, decoration: const InputDecoration(labelText: 'نام مشتری')),
      TextField(controller: phone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'شماره موبایل')),
      const SizedBox(height: 12), const Text('روش دریافت'),
      ...['پیک', 'تحویل حضوری'].map((v) => RadioListTile(title: Text(v), value: v, groupValue: receive, onChanged: (x) => setState(() => receive = x!))),
      if (receive == 'پیک') TextField(controller: address, decoration: const InputDecoration(labelText: 'آدرس کامل')),
      const Text('روش پرداخت'),
      ...['کارت‌به‌کارت', 'پرداخت هنگام تحویل'].map((v) => RadioListTile(title: Text(v), value: v, groupValue: payment, onChanged: (x) => setState(() => payment = x!))),
      Text('مبلغ محصولات: ${money(widget.total)} تومان'),
      const SizedBox(height: 12),
      FilledButton(onPressed: () {
        if (name.text.trim().isEmpty || phone.text.trim().isEmpty || (receive == 'پیک' && address.text.trim().isEmpty)) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('نام، موبایل و آدرس لازم را وارد کنید.'))); return;
        }
        showDialog(context: context, builder: (_) => const AlertDialog(title: Text('اتصال سرویس لازم است'), content: Text('ظاهر اپ آماده است؛ ثبت آنلاین سفارش پس از اتصال سرویس امن فعال می‌شود.')));
      }, child: const Text('ثبت سفارش')),
    ]));
}
