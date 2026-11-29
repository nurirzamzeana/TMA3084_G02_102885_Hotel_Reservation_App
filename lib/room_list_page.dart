// Student: Nurirzam Zeana Binti Muhammad Zamri
// Matrix Number: 102885
// Group: G02
// Course: TMA3084 Software Engineering Laboratory
// Lab 06 Lesson 08

import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import 'room_type.dart';

class RoomListPage extends StatefulWidget {
  const RoomListPage({
    super.key,
    required this.preferred,
    required this.guests,
    required this.checkIn,
  });

  final RoomPreference preferred;
  final int guests;
  final String checkIn;

  @override
  State<RoomListPage> createState() => _RoomListPageState();
}

class _RoomListPageState extends State<RoomListPage>
    with SingleTickerProviderStateMixin {
  late final List<RoomType> _rooms;
  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void initState() {
    super.initState();
    _rooms = buildRooms(widget.preferred);
    _intro.forward();
  }

  @override
  void dispose() {
    _intro.dispose();
    super.dispose();
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: const BoxDecoration(
            color: kCream,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: kGold, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(child: Text(text, style: serifStyle(size: 18))),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final guestText =
        widget.guests == 1 ? '1 guest' : '${widget.guests} guests';

    return Scaffold(
      appBar: AppBar(
        title: Text('Choose Your Room', style: serifStyle(size: 22)),
        centerTitle: true,
        backgroundColor: kIvory,
        foregroundColor: kCharcoal,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Reveal(
              animation: _intro,
              order: 0,
              child: LuxCard(
                child: Column(
                  children: [
                    _infoRow(
                      Icons.calendar_month_outlined,
                      'Check-in ${widget.checkIn}',
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Divider(color: kBorder, height: 1),
                    ),
                    _infoRow(Icons.people_outline, guestText),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
            Reveal(
              animation: _intro,
              order: 1,
              child: Text(
                'SELECT YOUR ROOM',
                style: eyebrowStyle(color: kBrown),
              ),
            ),
            const SizedBox(height: 12),
            Reveal(
              animation: _intro,
              order: 2,
              child: Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: kBorder),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x12000000),
                      blurRadius: 24,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),
                child: ExpansionPanelList(
                  elevation: 0,
                  dividerColor: kBorder,
                  expansionCallback: (int index, bool isExpanded) {
                    setState(() => _rooms[index].isExpanded = isExpanded);
                  },
                  children: _rooms.map<ExpansionPanel>((RoomType room) {
                    return ExpansionPanel(
                      backgroundColor: Colors.white,
                      isExpanded: room.isExpanded,
                      canTapOnHeader: true,
                      headerBuilder: (BuildContext context, bool isExpanded) {
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 6,
                          ),
                          // Animation 2: the icon circle smoothly changes
                          // colour and size when the room opens or closes.
                          leading: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                            width: isExpanded ? 50 : 44,
                            height: isExpanded ? 50 : 44,
                            decoration: BoxDecoration(
                              color: isExpanded ? kCharcoal : kCream,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              room.icon,
                              color: isExpanded ? kChampagne : kGold,
                            ),
                          ),
                          title: Text(room.name, style: serifStyle(size: 18)),
                          subtitle: room.preference == widget.preferred
                              ? Text('Your pick', style: eyebrowStyle())
                              : null,
                        );
                      },
                      body: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            room.description,
                            style: const TextStyle(
                              fontSize: 15,
                              height: 1.5,
                              color: kBrown,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}