import 'package:flutter/material.dart';

void main() => runApp(const AdminApp());
const red = Color(0xFFD83A24);

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(debugShowCheckedModeBanner: false, title: 'مدیریت هات پیکو',
    theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: red), scaffoldBackgroundColor: const Color(0xFFFFF8F1)),
    home: const Directionality(textDirection: TextDirection.rtl, child: AdminHome()));
}

class AdminHome extends StatefulWidget {
  const AdminHome({super.key});
  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  int tab = 0;
  bool isOpen = true;
  final shop = TextEditingController(text: 'هات پیکو');
  final city = TextEditingController(text: 'رامهرمز');
  final fee = TextEditingController(text: '30000');

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('مدیریت هات پیکو', style: TextStyle(fontWeight: FontWeight.w900))),
    body: [dashboard(), orders(), products(), settings()][tab],
    bottomNavigationBar: NavigationBar(selectedIndex: tab, onDestinationSelected: (v) => setState(() => tab = v),
      destinations: const [NavigationDestination(icon: Icon(Icons.dashboard), label: 'داشبورد'),
        NavigationDestination(icon: Icon(Icons.receipt_long), label: 'سفارش‌ها'),
        NavigationDestination(icon: Icon(Icons.restaurant_menu), label: 'محصولات'),
        NavigationDestination(icon: Icon(Icons.settings), label: 'تنظیمات')]),
  );

  Widget dashboard() => ListView(padding: const EdgeInsets.all(16), children: [
    Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: red, borderRadius: BorderRadius.circular(22)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('سلام مدیر هات پیکو 👋', style: TextStyle(color: Colors.white, fontSize: 21, fontWeight: FontWeight.bold)),
        Text(isOpen ? 'فروشگاه باز است' : 'فروشگاه تعطیل است', style: const TextStyle(color: Colors.white)),
        Switch(value: isOpen, onChanged: (v) => setState(() => isOpen = v), activeColor: Colors.white),
      ])),
    const SizedBox(height: 16),
    Wrap(spacing: 10, runSpacing: 10, children: [stat('سفارش جدید', '۰', Icons.notifications), stat('در حال آماده‌سازی', '۰', Icons.soup_kitchen),
      stat('آماده تحویل', '۰', Icons.check_circle), stat('فروش امروز', '۰ تومان', Icons.payments)]),
    const Card(child: ListTile(leading: Icon(Icons.cloud_outlined), title: Text('سرویس آنلاین هنوز متصل نیست'),
      subtitle: Text('پس از راه‌اندازی API، سفارش‌ها و تغییرات بین دو اپ همگام می‌شوند.'))),
  ]);

  Widget stat(String title, String value, IconData icon) => SizedBox(width: MediaQuery.of(context).size.width / 2 - 22,
    child: Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start,
      children: [Icon(icon, color: red), Text(value, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)), Text(title)]))));

  Widget orders() => const Center(child: Padding(padding: EdgeInsets.all(24),
    child: Text('سفارش‌ها پس از اتصال سرویس آنلاین اینجا نمایش داده می‌شوند.', textAlign: TextAlign.center)));

  Widget products() => ListView(padding: const EdgeInsets.all(16), children: [
    const Text('مدیریت محصولات', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
    ...['پیتزا پپرونی', 'پیتزا مخصوص هات پیکو', 'پیتزا مرغ و قارچ', 'پیتزا سبزیجات'].map((s) => Card(child: ListTile(
      leading: const Icon(Icons.local_pizza, color: red), title: Text(s), trailing: const Icon(Icons.edit)))),
    FilledButton.icon(onPressed: () => message('افزودن محصول با اتصال سرویس آنلاین فعال می‌شود.'),
      icon: const Icon(Icons.add), label: const Text('افزودن محصول')),
  ]);

  Widget settings() => ListView(padding: const EdgeInsets.all(16), children: [
    const Text('تنظیمات فروشگاه', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
    TextField(controller: shop, decoration: const InputDecoration(labelText: 'نام فروشگاه')),
    TextField(controller: city, decoration: const InputDecoration(labelText: 'شهر')),
    TextField(controller: fee, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'هزینه ثابت ارسال (تومان)')),
    SwitchListTile(value: isOpen, onChanged: (v) => setState(() => isOpen = v), title: const Text('فروشگاه فعال است')),
    const ListTile(leading: Icon(Icons.schedule), title: Text('ساعت کاری و تعطیلات')),
    const ListTile(leading: Icon(Icons.credit_card), title: Text('اطلاعات کارت‌به‌کارت')),
    const ListTile(leading: Icon(Icons.campaign), title: Text('بنرها و تبلیغات')),
    const ListTile(leading: Icon(Icons.palette), title: Text('رنگ و ظاهر اپ مشتری')),
    const ListTile(leading: Icon(Icons.delivery_dining), title: Text('پیک و زمان آماده‌سازی')),
    FilledButton(onPressed: () => message('ذخیره آنلاین پس از اتصال سرویس امن فعال می‌شود.'), child: const Text('ذخیره تنظیمات')),
  ]);

  void message(String value) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
}
