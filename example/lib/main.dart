import 'package:elegant_radio_button_group/elegant_radio_button_group.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const MyApp());

enum Plan { free, pro, team, enterprise }

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Elegant radio buttons',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.red),
      home: const PlanPage(),
    );
  }
}

class PlanPage extends StatefulWidget {
  const PlanPage({super.key});

  @override
  State<PlanPage> createState() => _PlanPageState();
}

class _PlanPageState extends State<PlanPage> {
  Plan? _plan = Plan.free;

  void _select(Plan? plan) => setState(() => _plan = plan);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choose a plan')),
      body: RadioGroup<Plan>(
        groupValue: _plan,
        onChanged: _select,
        child: Column(
          children: <Widget>[
            ListTile(
              leading: const ElegantRadioButton<Plan>(value: Plan.free),
              title: const Text('Free'),
              onTap: () => _select(Plan.free),
            ),
            ListTile(
              leading: const ElegantRadioButton<Plan>(value: Plan.pro),
              title: const Text('Pro'),
              onTap: () => _select(Plan.pro),
            ),
            ListTile(
              leading: const ElegantRadioButton<Plan>(
                value: Plan.team,
                activeColor: Colors.teal,
              ),
              title: const Text('Team (its own color)'),
              onTap: () => _select(Plan.team),
            ),
            const ListTile(
              enabled: false,
              leading: ElegantRadioButton<Plan>(
                value: Plan.enterprise,
                enabled: false,
              ),
              title: Text('Enterprise (disabled)'),
            ),
          ],
        ),
      ),
    );
  }
}
