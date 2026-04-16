import 'package:flutter/material.dart';

class EarningsPage extends StatefulWidget {
  final int initialTab;
  const EarningsPage({super.key, this.initialTab = 0});

  @override
  State<EarningsPage> createState() => _EarningsPageState();
}

class _EarningsPageState extends State<EarningsPage> {
  int _selectedBarIndex = -1;

  final List<double> _weeklyValues = [40000, 43000, 200, 55000, 45000, 38000, 60000];
  final List<String> _weekLabels = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      initialIndex: widget.initialTab,
      child: Scaffold(
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.white,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text('Revenus', style: TextStyle(color: Colors.black)),
          centerTitle: true,
          bottom: const TabBar(
            indicatorColor: Colors.amber,
            labelColor: Colors.black,
            unselectedLabelColor: Colors.grey,
            tabs: [
              Tab(text: "AUJOURD'HUI"),
              Tab(text: "HEBDOMADAIRE"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildScrollView(
              amountText: "547 500 GNF",
              subtitle: "Lun, 18 Fév 2025",
              trips: "15",
              hours: "8:30",
              cashTrip: "224 800 GNF",
              course: "402 500 GNF",
              commission: "200 000 GNF",
              total: "460 750 GNF",
            ),
            _buildScrollView(
              amountText: "1 547 500 GNF",
              subtitle: "Semaine du 18 Fév 2025",
              trips: "45",
              hours: "38:30",
              cashTrip: "994 800 GNF",
              course: "402 500 GNF",
              commission: "200 000 GNF",
              total: "4 607 500 GNF",
              includeChart: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScrollView({
    required String amountText,
    required String subtitle,
    required String trips,
    required String hours,
    required String cashTrip,
    required String course,
    required String commission,
    required String total,
    bool includeChart = false,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 24),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: IntrinsicHeight(
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  _buildTopCard(amountText: amountText, subtitle: subtitle),
                  const SizedBox(height: 14),

                  if (includeChart) _buildWeeklyChart(),

                  const SizedBox(height: 12),
                  _buildThreeStats(trips: trips, hours: hours, cashTrip: cashTrip),
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  _buildLineItem("Course (tarifs)", course),
                  _buildLineItem("Commission", commission),
                  const Divider(height: 1),
                  _buildTotal("Total des revenus", total),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildWeeklyChart() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 18.0, horizontal: 12),
          child: Column(
            children: [
              SizedBox(
                height: 160,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(_weeklyValues.length, (i) {
                    final maxVal = _weeklyValues.reduce((a, b) => a > b ? a : b);
                    final heightFactor = (_weeklyValues[i] / maxVal).clamp(0.12, 1.0);
                    final barHeight = heightFactor * 100;
                    final isSelected = _selectedBarIndex == i;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() => _selectedBarIndex = isSelected ? -1 : i);
                        },
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (isSelected)
                              Container(
                                margin: const EdgeInsets.only(bottom: 6),
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.amber.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  "${_weeklyValues[i].toStringAsFixed(0)} GNF",
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                ),
                              )
                            else
                              const SizedBox(height: 10),
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              height: barHeight,
                              margin: const EdgeInsets.symmetric(horizontal: 6),
                              decoration: BoxDecoration(
                                color: isSelected ? const Color(0xFF0B2340) : Colors.grey.shade300,
                                borderRadius: BorderRadius.circular(6),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(_weekLabels[i],
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopCard({required String amountText, required String subtitle}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18.0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8)],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 6)],
              ),
              child: Text(amountText,
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blue)),
            ),
            const SizedBox(height: 8),
            Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 13)),
          ],
        ),
      ),
    );
  }

  Widget _buildThreeStats({required String trips, required String hours, required String cashTrip}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18.0),
      child: Row(
        children: [
          Expanded(child: _statBox(label: "Trajets", value: trips)),
          const SizedBox(width: 8),
          Expanded(child: _statBox(label: "Heures en ligne", value: hours)),
          const SizedBox(width: 8),
          Expanded(child: _statBox(label: "Course en espèces", value: cashTrip)),
        ],
      ),
    );
  }

  Widget _statBox({required String label, required String value}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildLineItem(String label, String amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 8),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(color: Colors.grey))),
          Text(amount, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildTotal(String label, String amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 14),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.amber))),
          Text(amount, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.amber)),
        ],
      ),
    );
  }
}
