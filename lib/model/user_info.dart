class Paging {
  Paging({
    required this.hasMore,
    required this.list,
    required this.page,
    required this.pageSize,
    required this.total,
    required this.totalPage,
  });

  final bool hasMore;
  final List<UserInfo> list;
  final int page;
  final int pageSize;
  final int total;
  final int totalPage;

  factory Paging.fromJson(Map<String, dynamic> json) {
    return Paging(
      hasMore: json['hasMore'] as bool? ?? false,
      // 不能用 `as List<UserInfo>`：jsonDecode 出来的是 List<dynamic>，
      // List 不变型，整体强转必然抛 TypeError，只能逐项解析。
      list: (json['list'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(UserInfo.fromJson)
          .toList(),
      page: json['page'] as int? ?? 1,
      pageSize: json['pageSize'] as int? ?? 30,
      total: json['total'] as int? ?? 0,
      totalPage: json['totalPage'] as int? ?? 0,
    );
  }
}

class UserInfo {
  UserInfo({
    required this.accountCertInfo,
    required this.avatarSignature,
    required this.avatarSmall,
    required this.avatarThumb,
    required this.birthdayHideLevel,
    required this.blessEndTime,
    required this.commerceUserLevel,
    required this.customVerify,
    required this.enterpriseVerifyReason,
    required this.followStatus,
    required this.followerStatus,
    required this.followerCount,
    required this.followingCount,
    required this.totalFavorited,
    required this.hasEAccountRole,
    required this.imActiveness,
    required this.imRoleIds,
    required this.isBlock,
    required this.isImOverseaUser,
    required this.nickname,
    required this.secUid,
    required this.shortId,
    required this.signature,
    required this.socialRelationSubType,
    required this.socialRelationType,
    required this.storeRegion,
    required this.uid,
    required this.uniqueId,
    required this.verificationType,
    required this.webcastSpInfo,
    required this.withCommerceEntry,
  });

  final String? accountCertInfo;
  final String? avatarSignature;
  final Avatar? avatarSmall;
  final Avatar? avatarThumb;
  final int? birthdayHideLevel;
  final int? blessEndTime;
  final int? commerceUserLevel;
  final String? customVerify;
  final String? enterpriseVerifyReason;
  final int? followStatus;
  final int? followerStatus;
  final int? followerCount;
  final int? followingCount;
  final int? totalFavorited;
  final bool? hasEAccountRole;
  final int? imActiveness;
  final List<dynamic> imRoleIds;
  final bool? isBlock;
  final int? isImOverseaUser;
  final String? nickname;
  final String? secUid;
  final String? shortId;
  final String? signature;
  final int? socialRelationSubType;
  final int? socialRelationType;
  final String? storeRegion;
  final String? uid;
  final String? uniqueId;
  final int? verificationType;
  final WebcastSpInfo? webcastSpInfo;
  final bool? withCommerceEntry;

  factory UserInfo.fromJson(Map<String, dynamic> json) {
    return UserInfo(
      accountCertInfo: json["account_cert_info"],
      avatarSignature: json["avatar_signature"],
      avatarSmall: json["avatar_small"] == null
          ? null
          : Avatar.fromJson(json["avatar_small"]),
      avatarThumb: json["avatar_thumb"] == null
          ? null
          : Avatar.fromJson(json["avatar_thumb"]),
      birthdayHideLevel: json["birthday_hide_level"],
      blessEndTime: json["bless_end_time"],
      commerceUserLevel: json["commerce_user_level"],
      customVerify: json["custom_verify"],
      enterpriseVerifyReason: json["enterprise_verify_reason"],
      followStatus: json["follow_status"],
      followerStatus: json["follower_status"],
      followerCount: json["follower_count"],
      followingCount: json["following_count"],
      totalFavorited: json["total_favorited"],
      hasEAccountRole: json["has_e_account_role"],
      imActiveness: json["im_activeness"],
      imRoleIds: json["im_role_ids"] == null
          ? []
          : List<dynamic>.from(json["im_role_ids"]!.map((x) => x)),
      isBlock: json["is_block"],
      isImOverseaUser: json["is_im_oversea_user"],
      nickname: json["nickname"],
      secUid: json["sec_uid"],
      shortId: json["short_id"],
      signature: json["signature"],
      socialRelationSubType: json["social_relation_sub_type"],
      socialRelationType: json["social_relation_type"],
      storeRegion: json["store_region"],
      uid: json["uid"],
      uniqueId: json["unique_id"],
      verificationType: json["verification_type"],
      webcastSpInfo: json["webcast_sp_info"] == null
          ? null
          : WebcastSpInfo.fromJson(json["webcast_sp_info"]),
      withCommerceEntry: json["with_commerce_entry"],
    );
  }
}

class Avatar {
  Avatar({required this.uri, required this.urlList});

  final String? uri;
  final List<String> urlList;

  factory Avatar.fromJson(Map<String, dynamic> json) {
    return Avatar(
      uri: json["uri"],
      urlList: json["url_list"] == null
          ? []
          : List<String>.from(json["url_list"]!.map((x) => x)),
    );
  }
}

class WebcastSpInfo {
  WebcastSpInfo({required this.json});
  final Map<String, dynamic> json;

  factory WebcastSpInfo.fromJson(Map<String, dynamic> json) {
    return WebcastSpInfo(json: json);
  }
}
