import 'package:flutter/material.dart';

void main() => runApp(const VestaApp());

class AppState {
  static final stars = ValueNotifier<int>(100);
  static final premium = ValueNotifier<bool>(false);
}

class Gift {
  final String emoji;
  final String name;
  final int price;
  const Gift(this.emoji, this.name, this.price);
}

const gifts = [
  Gift('🌹', 'Роза', 10),
  Gift('🧸', 'Мишка', 25),
  Gift('🎂', 'Торт', 40),
  Gift('💎', 'Бриллиант', 100),
  Gift('🚀', 'Ракета', 250),
];

class Chat {
  final String name;
  final String last;
  final String time;
  const Chat(this.name, this.last, this.time);
}

const chats = [
  Chat('Алина', 'Привет! Как дела?', '12:40'),
  Chat('Максим', 'Созвонимся вечером?', '11:15'),
  Chat('Семья', 'Мама: Не забудь купить хлеб', 'Вчера'),
  Chat('Работа', 'Отчёт готов', 'Вчера'),
  Chat('Дима', 'Спасибо!', 'Пн'),
];

class Msg {
  final String text;
  final bool mine;
  Msg(this.text, this.mine);
}

class VestaApp extends StatelessWidget {
  const VestaApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF7C4DFF);
    return MaterialApp(
      title: 'Vesta',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: seed),
      darkTheme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: seed,
          brightness: Brightness.dark),
      home: const LoginScreen(),
    );
  }
}

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.local_fire_department,
                  size: 96, color: Color(0xFF7C4DFF)),
              const SizedBox(height: 12),
              Text('Vesta',
                  style: Theme.of(context)
                      .textTheme
                      .headlineLarge
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('Сообщения, звонки и подарки'),
              const SizedBox(height: 32),
              const TextField(
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'Номер телефона',
                  hintText: '+7 900 000 00 00',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const HomeScreen()),
                  ),
                  child: const Text('Продолжить'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vesta'),
        actions: [
          ValueListenableBuilder<int>(
            valueListenable: AppState.stars,
            builder: (_, v, __) => Chip(label: Text('⭐ $v')),
          ),
          IconButton(
            icon: const Icon(Icons.workspace_premium),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const PremiumScreen())),
          ),
        ],
      ),
      body: ListView.separated(
        itemCount: chats.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, i) {
          final c = chats[i];
          return ListTile(
            leading: CircleAvatar(child: Text(c.name[0])),
            title: Text(c.name),
            subtitle: Text(c.last, maxLines: 1, overflow: TextOverflow.ellipsis),
            trailing: Text(c.time),
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => ChatScreen(chat: c))),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: const Icon(Icons.edit),
      ),
    );
  }
}

class ChatScreen extends StatefulWidget {
  final Chat chat;
  const ChatScreen({super.key, required this.chat});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final controller = TextEditingController();
  late final List<Msg> messages;

  @override
  void initState() {
    super.initState();
    messages = [Msg(widget.chat.last, false)];
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void send() {
    final t = controller.text.trim();
    if (t.isEmpty) return;
    setState(() => messages.add(Msg(t, true)));
    controller.clear();
  }

  void openGifts() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Подарки за Stars',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            for (final g in gifts)
              ListTile(
                leading: Text(g.emoji, style: const TextStyle(fontSize: 28)),
                title: Text(g.name),
                trailing: Text('⭐ ${g.price}'),
                onTap: () {
                  Navigator.pop(ctx);
                  buy(g);
                },
              ),
          ],
        ),
      ),
    );
  }

  void buy(Gift g) {
    if (AppState.stars.value < g.price) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Недостаточно Stars')),
      );
      return;
    }
    AppState.stars.value -= g.price;
    setState(() => messages.add(Msg('${g.emoji} Подарок: ${g.name}', true)));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.chat.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.call),
            onPressed: () => openCall(false),
          ),
          IconButton(
            icon: const Icon(Icons.videocam),
            onPressed: () => openCall(true),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: messages.length,
              itemBuilder: (_, i) {
                final m = messages[i];
                return Align(
                  alignment:
                      m.mine ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: m.mine
                          ? scheme.primaryContainer
                          : scheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(m.text),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.card_giftcard),
                    onPressed: openGifts,
                  ),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      onSubmitted: (_) => send(),
                      decoration: const InputDecoration(
                        hintText: 'Сообщение',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  IconButton(icon: const Icon(Icons.send), onPressed: send),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void openCall(bool video) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CallScreen(name: widget.chat.name, video: video),
      ),
    );
  }
}

class CallScreen extends StatelessWidget {
  final String name;
  final bool video;
  const CallScreen({super.key, required this.name, required this.video});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 56,
              child: Text(name[0], style: const TextStyle(fontSize: 40)),
            ),
            const SizedBox(height: 20),
            Text(name,
                style: const TextStyle(color: Colors.white, fontSize: 28)),
            const SizedBox(height: 8),
            Text(
              video ? 'Видеозвонок (WebRTC скоро)' : 'Звонок (WebRTC скоро)',
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 60),
            FloatingActionButton(
              backgroundColor: Colors.red,
              onPressed: () => Navigator.pop(context),
              child: const Icon(Icons.call_end, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

class PremiumScreen extends StatelessWidget {
  const PremiumScreen({super.key});

  static const price = 150;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Vesta Premium')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Icon(Icons.workspace_premium, size: 80, color: Colors.amber),
          const SizedBox(height: 12),
          const ListTile(
              leading: Icon(Icons.check), title: Text('Эксклюзивные подарки')),
          const ListTile(
              leading: Icon(Icons.check), title: Text('Файлы до 4 ГБ')),
          const ListTile(
              leading: Icon(Icons.check), title: Text('Значок Premium у имени')),
          const ListTile(
              leading: Icon(Icons.check), title: Text('Расширенные темы')),
          const SizedBox(height: 16),
          ValueListenableBuilder<bool>(
            valueListenable: AppState.premium,
            builder: (context, isPremium, _) => FilledButton(
              onPressed: isPremium
                  ? null
                  : () {
                      if (AppState.stars.value < price) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Недостаточно Stars')),
                        );
                        return;
                      }
                      AppState.stars.value -= price;
                      AppState.premium.value = true;
                    },
              child: Text(isPremium
                  ? 'Premium активен ✓'
                  : 'Активировать за ⭐ $price'),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () {
              AppState.stars.value += 100;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Тестовое пополнение: +100 Stars')),
              );
            },
            child: const Text('Пополнить Stars (тест)'),
          ),
        ],
      ),
    );
  }
}
