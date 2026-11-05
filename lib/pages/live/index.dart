import 'package:admin/pages/live/live_data.dart';
import 'package:admin/widget/adaptive_player.dart';
import 'package:admin/widget/message_input.dart';
import 'package:flutter/material.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

class LivePage extends StatelessWidget {
  const LivePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: liveDemo()),
        Positioned.fill(
          child: Align(
            alignment: Alignment.bottomLeft,
            // 用 FractionallySizedBox 而不是 Align 的 factor：后者只按子级
            // 尺寸收缩，Column 会按整屏高度布局，导致溢出且点击区域错位。
            child: Padding(
              padding: const EdgeInsets.only(bottom: 60, left: 10),
              child: ShadResponsiveBuilder(
                builder: (context, breakpoint) {
                  final isLarge = breakpoint <= ShadTheme.of(context).breakpoints.sm;
                  return FractionallySizedBox(
                    widthFactor: isLarge? 1: 0.5,
                    heightFactor: 0.45,
                    child: ScrollMessage(),
                  );
                }
              ),
            ),
          ),
        ),
      ],
    );
  }
}

Widget liveDemo() {
  return ClipRRect(
    borderRadius: BorderRadius.circular(10),
    child: ColoredBox(
      color: Colors.black,
      child: AdaptivePlayer(
        // url: "https://cn-gddg-cm-01-03.bilivideo.com/live-bvc/223995/live_4shlc_SIEoshO_2eydl_av1/index.m3u8?expires=1793443803&len=0&oi=0x24098a55e7419d21dc139d07cc8eeaee&pt=web&qn=400&trid=10072c4645cc6e926b400406889c156ae5b9&bmt=2&sigparams=cdn,expires,len,oi,pt,qn,trid,bmt&cdn=cn-gotcha01&sign=e12b8f926ff1d7aac0f437a4ac24138c&site=99b513d4bfbe3f890d4556cba9079697&free_type=0&mid=4784649&sche=ban&bvchls=1&sid=cn-gddg-cm-01-03&chash=0&sg=lr&trace=8388673&isp=cm&rg=South&pv=Guangdong&hdr_type=0&p2p_type=1&source=puv3_onetier&deploy_env=prod&suffix=av1&flvsk=7b9ca197a822eebb7933bf2a49b49d0f744725dee82f7af10ed9e2f8ab79ec61&info_source=cache&score=100&cid=544641&origin_bitrate=671&codec=2&strategy_types=1&strategy_ids=201&media_type=0&sl=5&sk=11e6e03140d4fe707653c968459991d39414db270c064aa1f9cf437ed7a8e22e&hot_cdn=909709&pp=&vd=nc&zoneid_l=151371779&sid_l=live_4shlc_SIEoshO_2eydl_av1&src=puv3&order=1",
        url: 'https://cn-hbwh-cm-01-01.bilivideo.com/live-bvc/165501/live_6y87a0_S3LTUTR_sti7h_hevc/index.m3u8?expires=1793874200&len=0&oi=0x24098a55e7419d216d00f93833c6bcff&pt=web&qn=400&trid=100778314515b65c4a5849e527938f6aec4b&bmt=2&sigparams=cdn,expires,len,oi,pt,qn,trid,bmt&cdn=cn-gotcha01&sign=471d160b6ff508c10ae86c43a551ea87&site=f3d0e02bf41b4068590c6f24e45186ec&free_type=0&mid=4784649&sche=ban&bvchls=1&sid=cn-hbwh-cm-01-01&chash=1&sg=lr&trace=8388673&isp=cm&rg=South&pv=Guangdong&media_type=0&strategy_ids=35,35&sl=1&suffix=hevc&pp=&origin_bitrate=1745&score=50&cid=1852636821&flvsk=7b9ca197a822eebb7933bf2a49b49d0fa3b972d809077822b00547f07184a3da&deploy_env=prod&expected_qn=400&ld=yllg&hot_cdn=0&info_source=cache&strategy_types=0,1&p2p_type=1&strategy_id=35&strategy_type=0&hdr_type=0&sk=11e6e03140d4fe707653c968459991d3eaab8b3608b3675e163b63f9f0138bfc&source=puv3_onetier&codec=1&vd=nc&zoneid_l=151371779&sid_l=live_6y87a0_S3LTUTR_sti7h_hevc&src=puv3&order=1',
        live: true,
      ),
    ),
  );
}

class ScrollMessage extends StatefulWidget {
  const ScrollMessage({super.key});
  @override
  State<StatefulWidget> createState() {
    return _ScrollMessageState();
  }
}

class _ScrollMessageState extends State<StatefulWidget> {
  final _req = LiveData();
  @override
  void initState() {
    super.initState();
    _req.loadMessage();
  }

  @override
  void dispose() {
    _req.disconnect();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ListView 必须有确定高度，否则在 Column 里拿到无界约束会直接报错
        Expanded(
          child: ValueListenableBuilder<List<LiveModel>>(
            valueListenable: _req.messages,
            builder: (context, value, child) {
              return ScrollConfiguration(
                behavior: ScrollConfiguration.of(context)
                    .copyWith(scrollbars: false),
                child: ListView.separated(
                  reverse: true,
                  itemBuilder: (context, index) {
                    final LiveModel item = (value[index]);
                    return Align(
                      alignment: Alignment.centerLeft,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(87, 0, 0, 0),
                          ),
                          child: Row(
                            // 让气泡按内容收缩，而不是撑满整行
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${item.senderId}: ',
                                style: TextStyle(color: Colors.white70),
                              ),
                              // 只有 Flexible 直接放在 Row 里才会给 Text 一个有界宽度，
                              // Text 才能按剩余宽度换行
                              Flexible(
                                child: Text(
                                  item.payload.text,
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                  separatorBuilder: (_, _) => const SizedBox(height: 4),
                  itemCount: value.length,
                ),
              );
            },
          ),
        ),
        MessageInput(
          onSend: (text, clearInput) => _req.sendMessage(text, clearInput),
          sendEnabled: _req.isReady,
          // 直播页叠在黑色画面上，输入框用深色半透明底 + 白色文字
          cursorColor: Colors.white,
          style: const TextStyle(color: Colors.white),
          placeholderStyle: const TextStyle(color: Colors.grey),
          decoration: const ShadDecoration(color: Colors.black54),
        ),
      ],
    );
  }
}
