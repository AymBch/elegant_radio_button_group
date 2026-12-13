import 'package:elegant_radio_button_group/elegant_radio_button_group.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const MyApp());

enum Plan { free, pro, team, enterprise }

/// The styles shown at the bottom of the page.
const Map<String, ElegantRadioStyle> styles = <String, ElegantRadioStyle>{
  'standard': ElegantRadioStyle.standard,
  'check': ElegantRadioStyle.check,
  'bouncy': ElegantRadioStyle.bouncy,
  'icon': ElegantRadioStyle(
    dotRadius: 9,
    ringRadius: 13,
    icon: Icons.favorite,
    duration: Duration(milliseconds: 300),
    curve: Curves.easeOutBack,
  ),
};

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
  String? _style = 'standard';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Choose a plan')),
      body: ListView(
        children: <Widget>[
          RadioGroup<Plan>(
            groupValue: _plan,
            onChanged: (Plan? plan) => setState(() => _plan = plan),
            child: const Column(
              children: <Widget>[
                ElegantRadioListTile<Plan>(
                  value: Plan.free,
                  title: Text('Free'),
                ),
                ElegantRadioListTile<Plan>(
                  value: Plan.pro,
                  title: Text('Pro'),
                  subtitle: Text('With a check mark'),
                  style: ElegantRadioStyle.check,
                ),
                ElegantRadioListTile<Plan>(
                  value: Plan.team,
                  title: Text('Team'),
                  subtitle: Text('In its own color'),
                  activeColor: Colors.teal,
                ),
                ElegantRadioListTile<Plan>(
                  value: Plan.enterprise,
                  title: Text('Enterprise'),
                  enabled: false,
                ),
              ],
            ),
          ),
          const Divider(),
          RadioGroup<String>(
            groupValue: _style,
            onChanged: (String? style) => setState(() => _style = style),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: <Widget>[
                for (final MapEntry<String, ElegantRadioStyle> entry
                    in styles.entries)
                  Column(
                    children: <Widget>[
                      ElegantRadioButton<String>(
                        value: entry.key,
                        style: entry.value,
                      ),
                      Text(entry.key),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
