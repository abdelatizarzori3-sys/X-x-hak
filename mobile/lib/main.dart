// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'api_client.dart';

void main() => runApp(const CyberXProApp());

const modules = <SecurityModule>[
  SecurityModule('جرد الأصول', 'تنظيم النطاق والأصول المصرح بها', Icons.inventory_2_outlined),
  SecurityModule('مراجعة DNS', 'عرض سجلات DNS العامة ومراجعتها', Icons.dns_outlined),
  SecurityModule('معلومات النطاق', 'ملخص معلومات النطاق وتواريخه العامة', Icons.language),
  SecurityModule('شهادة TLS', 'مراجعة صلاحية الشهادة وسلسلتها', Icons.verified_user_outlined),
  SecurityModule('تحقق HTTPS', 'مراجعة التحويل إلى اتصال آمن', Icons.lock_outline),
  SecurityModule('ترويسات الحماية', 'مراجعة ترويسات HTTP الأمنية', Icons.security_outlined),
  SecurityModule('قائمة التعرض العام', 'قائمة تحقق دفاعية للخدمات المكشوفة', Icons.visibility_outlined),
  SecurityModule('ملفات الموقع العامة', 'مراجعة robots.txt و sitemap.xml', Icons.article_outlined),
  SecurityModule('التوافر والاستجابة', 'متابعة التوافر وزمن الاستجابة', Icons.monitor_heart_outlined),
  SecurityModule('التقرير والمعالجة', 'تجميع النتائج وخطوات الإصلاح', Icons.assignment_outlined),
];

class SecurityModule {
  const SecurityModule(this.name, this.description, this.icon);
  final String name;
  final String description;
  final IconData icon;
}

class CyberXProApp extends StatelessWidget {
  const CyberXProApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'CyberX Pro',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF13B8A6), brightness: Brightness.dark),
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFF07111F),
          cardTheme: const CardThemeData(color: Color(0xFF111F31), elevation: 0),
        ),
        home: const Directionality(textDirection: TextDirection.rtl, child: DashboardPage()),
      );
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});
  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int tab = 0;
  final List<AuthorizationRecord> authorizations = [];
  final ApiClient api = ApiClient();
  bool? backendHealthy;
  String? backendError;

  @override
  void initState() {
    super.initState();
    _checkBackend();
    _loadAuthorizations();
  }

  Future<void> _checkBackend() async {
    if (!api.isConfigured) return;
    try {
      final healthy = await api.health();
      if (mounted) setState(() { backendHealthy = healthy; backendError = null; });
    } catch (error) {
      if (mounted) setState(() { backendHealthy = false; backendError = error.toString(); });
    }
  }

  Future<void> _loadAuthorizations() async {
    if (!api.isConfigured) return;
    try {
      final remote = await api.fetchAuthorizations();
      if (!mounted) return;
      setState(() {
        authorizations
          ..clear()
          ..addAll(remote.map((item) => AuthorizationRecord(
            asset: item['asset'] as String,
            owner: item['owner'] as String,
            scope: item['scope'] as String,
            expiry: DateTime.parse(item['expiresAt'] as String),
          )));
      });
    } catch (error) {
      if (mounted) setState(() { backendHealthy = false; backendError = error.toString(); });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(children: [Icon(Icons.shield_moon_outlined), SizedBox(width: 10), Text('CyberX Pro')]),
        actions: [IconButton(onPressed: () => _showPolicy(context), icon: const Icon(Icons.info_outline), tooltip: 'سياسة الاستخدام')],
      ),
      body: tab == 0 ? _home() : AuthorizationPage(records: authorizations, onAdd: _addAuthorization),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (value) => setState(() => tab = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.fact_check_outlined), selectedIcon: Icon(Icons.fact_check), label: 'التفويضات'),
        ],
      ),
    );
  }

  Widget _home() => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF123B50), Color(0xFF14243A)]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('منصة الأمن السيبراني الدفاعي', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('أدوات مراجعة آمنة للأصول التي تملكها أو لديك تصريح مكتوب لاختبارها.'),
              SizedBox(height: 14),
              Row(children: [Icon(Icons.verified_user, color: Color(0xFF40D7B5)), SizedBox(width: 8), Text('التحقق من التفويض مطلوب قبل أي تقييم')]),
            ]),
          ),
          const SizedBox(height: 12),
          Card(child: ListTile(
            leading: Icon(api.isConfigured ? (backendHealthy == true ? Icons.cloud_done : Icons.cloud_off) : Icons.cloud_queue,
              color: api.isConfigured && backendHealthy == true ? const Color(0xFF40D7B5) : Colors.orangeAccent),
            title: Text(!api.isConfigured ? 'الخادم غير مضبوط' : backendHealthy == true ? 'الخادم متصل' : backendHealthy == false ? 'تعذر الاتصال بالخادم' : 'جارٍ الاتصال بالخادم'),
            subtitle: Text(!api.isConfigured ? 'شغّل التطبيق مع CYBERX_API_BASE_URL لربط واجهة الهاتف بالخادم.' : backendError ?? api.baseUrl),
            trailing: IconButton(onPressed: _checkBackend, icon: const Icon(Icons.refresh), tooltip: 'إعادة الاتصال'),
          )),
          const SizedBox(height: 12),
          Row(children: [
            const Expanded(child: Text('وحدات التقييم', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
            Chip(label: Text('${modules.length} وحدات')),
          ]),
          const SizedBox(height: 8),
          ...modules.asMap().entries.map((entry) {
            final index = entry.key;
            final module = entry.value;
            return Card(
              margin: const EdgeInsets.only(bottom: 9),
              child: ListTile(
                leading: CircleAvatar(backgroundColor: const Color(0xFF173B4B), child: Icon(module.icon, color: const Color(0xFF54D9C1))),
                title: Text('${index + 1}. ${module.name}', style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(module.description),
                trailing: const Icon(Icons.chevron_left),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ModulePage(module: module))),
              ),
            );
          }),
          const SizedBox(height: 8),
          const Text('الإصدار التأسيسي: يعرض الوحدات ويسجل التفويضات محلياً. تنفيذ الفحوصات وربط قاعدة البيانات سيضاف بعد استكمال طبقة الخادم والتحقق.', style: TextStyle(color: Colors.white60, height: 1.5)),
        ],
      );

  Future<void> _addAuthorization(AuthorizationRecord record) async {
    if (api.isConfigured) {
      await api.createAuthorization({
        'asset': record.asset,
        'owner': record.owner,
        'scope': record.scope,
        'expiresAt': record.expiry.toUtc().toIso8601String(),
        'accepted': true,
      });
      await _loadAuthorizations();
      if (mounted) setState(() => backendHealthy = true);
    } else {
      setState(() => authorizations.add(record));
    }
  }

  void _showPolicy(BuildContext context) => showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('سياسة الاستخدام'),
          content: const Text('يُستخدم CyberX Pro فقط على الأصول المملوكة لك أو التي لديك تصريح مكتوب لتقييمها. لا تتضمن النسخة التأسيسية استغلال الثغرات أو تخمين كلمات المرور أو تعطيل الخدمات.'),
          actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('حسناً'))],
        ),
      );
}

class ModulePage extends StatelessWidget {
  const ModulePage({super.key, required this.module});
  final SecurityModule module;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(module.name)),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(module.icon, size: 52, color: const Color(0xFF54D9C1)),
            const SizedBox(height: 18),
            Text(module.description, style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 18),
            const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('هذه الوحدة ضمن كتالوج التقييم الدفاعي. لن يبدأ أي فحص شبكي في هذه النسخة التأسيسية. أضف التفويض ونطاق العمل أولاً، ثم تُفعّل عمليات التقييم بعد ربط محرك الفحص الآمن.'))),
          ]),
        ),
      );
}

class AuthorizationRecord {
  AuthorizationRecord({required this.asset, required this.owner, required this.scope, required this.expiry});
  final String asset;
  final String owner;
  final String scope;
  final DateTime expiry;
}

class AuthorizationPage extends StatefulWidget {
  const AuthorizationPage({super.key, required this.records, required this.onAdd});
  final List<AuthorizationRecord> records;
  final Future<void> Function(AuthorizationRecord) onAdd;
  @override
  State<AuthorizationPage> createState() => _AuthorizationPageState();
}

class _AuthorizationPageState extends State<AuthorizationPage> {
  final asset = TextEditingController();
  final owner = TextEditingController();
  final scope = TextEditingController();
  DateTime expiry = DateTime.now().add(const Duration(days: 30));
  bool accepted = false;

  @override
  void dispose() {
    asset.dispose(); owner.dispose(); scope.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    if (asset.text.trim().isEmpty || owner.text.trim().isEmpty || scope.text.trim().isEmpty || !accepted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('أكمل البيانات وأكد وجود تصريح مكتوب.')));
      return;
    }
    try {
      await widget.onAdd(AuthorizationRecord(asset: asset.text.trim(), owner: owner.text.trim(), scope: scope.text.trim(), expiry: expiry));
      if (!mounted) return;
      asset.clear(); owner.clear(); scope.clear();
      setState(() => accepted = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم تسجيل التفويض ${ApiClient.isConfiguredGlobally ? 'على الخادم' : 'محلياً على هذا الجهاز'}.')));
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('فشل الحفظ على الخادم: $error')));
    }
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
        const Text('إدارة التفويضات', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('سجّل نطاقاً تملك حق تقييمه أو لديك تصريح مكتوب بشأنه. البيانات في هذه النسخة محفوظة مؤقتاً داخل جلسة التطبيق.'),
        const SizedBox(height: 16),
        TextField(controller: asset, decoration: const InputDecoration(labelText: 'النطاق أو الأصل (مثال: example.com)', border: OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(controller: owner, decoration: const InputDecoration(labelText: 'المالك / الجهة المصرّحة', border: OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(controller: scope, maxLines: 2, decoration: const InputDecoration(labelText: 'نطاق الإذن والأنشطة المسموحة', border: OutlineInputBorder())),
        const SizedBox(height: 10),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('تاريخ انتهاء التصريح'),
          subtitle: Text('${expiry.year}-${expiry.month.toString().padLeft(2, '0')}-${expiry.day.toString().padLeft(2, '0')}'),
          trailing: const Icon(Icons.calendar_month),
          onTap: () async {
            final chosen = await showDatePicker(context: context, initialDate: expiry, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 730)));
            if (chosen != null) setState(() => expiry = chosen);
          },
        ),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          value: accepted,
          onChanged: (value) => setState(() => accepted = value ?? false),
          title: const Text('أؤكد أن لدي تصريحاً مكتوباً وسارياً لهذا النطاق.'),
          controlAffinity: ListTileControlAffinity.leading,
        ),
        FilledButton.icon(onPressed: _add, icon: const Icon(Icons.add), label: const Text('تسجيل التفويض')),
        const Divider(height: 30),
        Text('التفويضات المسجلة (${widget.records.length})', style: const TextStyle(fontWeight: FontWeight.bold)),
        ...widget.records.map((record) => Card(child: ListTile(
          leading: const Icon(Icons.verified_user_outlined, color: Color(0xFF54D9C1)),
          title: Text(record.asset),
          subtitle: Text('${record.owner} • ${record.scope}\nينتهي: ${record.expiry.toLocal().toString().split(' ').first}'),
          isThreeLine: true,
        ))),
      ]);
}
