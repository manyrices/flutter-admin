import 'package:admin/widget/adaptive_player.dart';
import 'package:flutter/material.dart';

class LivePage extends StatelessWidget {
  const LivePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: ColoredBox(
        color: Colors.black,
        child: AdaptivePlayer(
          // url: "https://cn-gddg-cm-01-03.bilivideo.com/live-bvc/223995/live_4shlc_SIEoshO_2eydl_av1/index.m3u8?expires=1793443803&len=0&oi=0x24098a55e7419d21dc139d07cc8eeaee&pt=web&qn=400&trid=10072c4645cc6e926b400406889c156ae5b9&bmt=2&sigparams=cdn,expires,len,oi,pt,qn,trid,bmt&cdn=cn-gotcha01&sign=e12b8f926ff1d7aac0f437a4ac24138c&site=99b513d4bfbe3f890d4556cba9079697&free_type=0&mid=4784649&sche=ban&bvchls=1&sid=cn-gddg-cm-01-03&chash=0&sg=lr&trace=8388673&isp=cm&rg=South&pv=Guangdong&hdr_type=0&p2p_type=1&source=puv3_onetier&deploy_env=prod&suffix=av1&flvsk=7b9ca197a822eebb7933bf2a49b49d0f744725dee82f7af10ed9e2f8ab79ec61&info_source=cache&score=100&cid=544641&origin_bitrate=671&codec=2&strategy_types=1&strategy_ids=201&media_type=0&sl=5&sk=11e6e03140d4fe707653c968459991d39414db270c064aa1f9cf437ed7a8e22e&hot_cdn=909709&pp=&vd=nc&zoneid_l=151371779&sid_l=live_4shlc_SIEoshO_2eydl_av1&src=puv3&order=1",
          url: 'https://gcalic.v.myalicdn.com/gc/zsslsjjfsd_1/index.m3u8',
          live: true,
        ),
      ),
    );
  }
}
