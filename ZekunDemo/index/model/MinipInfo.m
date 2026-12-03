//
//  MinipInfo.m
//  ZekunDemo
//

#import "MinipInfo.h"

#pragma mark - 取值辅助

/// 统一处理 NSNull / 类型不符，避免 `[NSNull isKindOfClass:]` 引起的崩溃。
static NSString * _Nullable ZKStringValue(id value) {
    if ([value isKindOfClass:[NSString class]]) {
        return value;
    }
    if ([value isKindOfClass:[NSNumber class]]) {
        return [value stringValue];
    }
    return nil;
}

static NSInteger ZKIntegerValue(id value) {
    if ([value isKindOfClass:[NSNumber class]]) {
        return [value integerValue];
    }
    if ([value isKindOfClass:[NSString class]]) {
        return [(NSString *)value integerValue];
    }
    return 0;
}

static id ZKObjectOrNull(id value) {
    return value ?: [NSNull null];
}

/// 依次尝试多个 key，取第一个非空字符串。用于兼容两套后端的字段命名。
static NSString * _Nullable ZKFirstString(NSDictionary *json, NSArray<NSString *> *keys) {
    for (NSString *key in keys) {
        NSString *value = ZKStringValue(json[key]);
        if (value.length) {
            return value;
        }
    }
    return nil;
}

#pragma mark - ZKMinipPackage

@implementation ZKMinipPackage

- (NSDictionary *)dictionaryRepresentation {
    return @{
        @"packageId": ZKObjectOrNull(self.packageId),
        @"url":       ZKObjectOrNull(self.url),
        @"size":      @(self.size),
        @"digest":    ZKObjectOrNull(self.digest),
        @"fileType":  @(self.fileType),
        @"root":      ZKObjectOrNull(self.root),
    };
}

+ (nullable instancetype)fromDictionary:(NSDictionary *)dictionary {
    if (![dictionary isKindOfClass:[NSDictionary class]]) {
        return nil;
    }
    ZKMinipPackage *package = [[ZKMinipPackage alloc] init];
    package.packageId = ZKStringValue(dictionary[@"packageId"]);
    package.url       = ZKStringValue(dictionary[@"url"]);
    package.size      = ZKIntegerValue(dictionary[@"size"]);
    package.digest    = ZKStringValue(dictionary[@"digest"]);
    package.fileType  = ZKIntegerValue(dictionary[@"fileType"]);
    package.root      = ZKStringValue(dictionary[@"root"]);
    return package;
}

/// 后端字段名：公有云 file_id/url/size；私有云 mappFileId/filePath/fileSize。
+ (nullable instancetype)fromCloudJSON:(NSDictionary *)json {
    if (![json isKindOfClass:[NSDictionary class]]) {
        return nil;
    }
    ZKMinipPackage *package = [[ZKMinipPackage alloc] init];
    package.packageId = ZKFirstString(json, @[@"file_id", @"mappFileId"]);
    package.url       = ZKFirstString(json, @[@"url", @"filePath"]);
    package.size      = ZKIntegerValue(json[@"size"] ?: json[@"fileSize"]);
    package.digest    = ZKStringValue(json[@"digest"]);
    package.fileType  = ZKIntegerValue(json[@"file_type"] ?: json[@"fileType"]);
    package.root      = ZKStringValue(json[@"root"]);
    return package.url.length ? package : nil;
}

@end

#pragma mark - ZKBaseLibraryVersion

@implementation ZKBaseLibraryVersion

- (NSDictionary *)dictionaryRepresentation {
    return @{
        @"versionName": ZKObjectOrNull(self.versionName),
        @"versionCode": @(self.versionCode),
    };
}

+ (nullable instancetype)fromDictionary:(NSDictionary *)dictionary {
    if (![dictionary isKindOfClass:[NSDictionary class]]) {
        return nil;
    }
    ZKBaseLibraryVersion *version = [[ZKBaseLibraryVersion alloc] init];
    version.versionName = ZKStringValue(dictionary[@"versionName"]);
    version.versionCode = ZKIntegerValue(dictionary[@"versionCode"]);
    return version;
}

@end

#pragma mark - ZKMinipInfo

@implementation ZKMinipInfo

- (NSDictionary *)dictionaryRepresentation {
    return @{
        @"appId":        ZKObjectOrNull(self.appId),
        @"appName":      ZKObjectOrNull(self.appName),
        @"appSlogan":    ZKObjectOrNull(self.appSlogan),
        @"appLogo":      ZKObjectOrNull(self.appLogo),
        @"appDesc":      ZKObjectOrNull(self.appDesc),
        @"version":      ZKObjectOrNull(self.version),
        @"instanceId":   ZKObjectOrNull(self.instanceId),
        @"serviceStatus": @(self.serviceStatus),
        @"minBaseLibrary": ZKObjectOrNull([self.minBaseLibrary dictionaryRepresentation]),
        @"package":      ZKObjectOrNull([self.package dictionaryRepresentation]),
    };
}

+ (nullable instancetype)fromDictionary:(NSDictionary *)dictionary {
    if (![dictionary isKindOfClass:[NSDictionary class]]) {
        return nil;
    }
    ZKMinipInfo *info = [[ZKMinipInfo alloc] init];
    info.appId         = ZKStringValue(dictionary[@"appId"]);
    info.appName       = ZKStringValue(dictionary[@"appName"]);
    info.appSlogan     = ZKStringValue(dictionary[@"appSlogan"]);
    info.appLogo       = ZKStringValue(dictionary[@"appLogo"]);
    info.appDesc       = ZKStringValue(dictionary[@"appDesc"]);
    info.version       = ZKStringValue(dictionary[@"version"]);
    info.instanceId    = ZKStringValue(dictionary[@"instanceId"]);
    info.serviceStatus = ZKIntegerValue(dictionary[@"serviceStatus"]);
    info.minBaseLibrary = [ZKBaseLibraryVersion fromDictionary:dictionary[@"minBaseLibrary"]];
    info.package        = [ZKMinipPackage fromDictionary:dictionary[@"package"]];
    return info;
}

/// 兼容两套后端：公有云 app_id / package，私有云 mappId / packageInfo（还可能嵌套在 data 里）。
+ (nullable instancetype)fromCloudJSON:(NSDictionary *)json {
    if (![json isKindOfClass:[NSDictionary class]]) {
        return nil;
    }
    // 私有云常把实体包在 data 层
    if (!json[@"mappId"] && [json[@"data"] isKindOfClass:[NSDictionary class]]) {
        json = json[@"data"];
    }

    ZKMinipInfo *info = [[ZKMinipInfo alloc] init];
    info.appId     = ZKFirstString(json, @[@"app_id", @"mappId"]);
    info.appName   = ZKFirstString(json, @[@"app_name", @"mappName"]);
    info.appSlogan = ZKFirstString(json, @[@"app_slogan", @"mappSlogan"]);
    info.appLogo   = ZKFirstString(json, @[@"app_logo", @"mappLogo"]);
    info.appDesc   = ZKFirstString(json, @[@"app_desc", @"mappDesc"]);
    info.version   = ZKStringValue(json[@"version"]);

    // 私有云没有 instance_id，用版本 ID 兜底（其语义同样是"某个具体版本"）
    info.instanceId = ZKFirstString(json, @[@"instance_id", @"mappVersionId"])
                   ?: info.version;

    info.serviceStatus = ZKIntegerValue(json[@"service_status"] ?: json[@"suspendService"]);

    NSDictionary *baseLib = json[@"min_sdk_version"];
    if ([baseLib isKindOfClass:[NSDictionary class]]) {
        ZKBaseLibraryVersion *version = [[ZKBaseLibraryVersion alloc] init];
        version.versionName = ZKStringValue(baseLib[@"version_name"]);
        version.versionCode = ZKIntegerValue(baseLib[@"version_code"]);
        info.minBaseLibrary = version;
    }

    NSDictionary *packageJSON = json[@"package"] ?: json[@"packageInfo"];
    info.package = [ZKMinipPackage fromCloudJSON:packageJSON];

    return info.appId.length ? info : nil;
}

@end

#pragma mark - ZKMinipPage

@implementation ZKMinipPage

+ (nullable instancetype)fromCloudJSON:(NSDictionary *)json {
    if (![json isKindOfClass:[NSDictionary class]]) {
        return nil;
    }

    ZKMinipPage *page = [[ZKMinipPage alloc] init];

    // 找列表：公有云 app_infos；私有云 data.entries
    NSArray *entries = nil;
    if ([json[@"app_infos"] isKindOfClass:[NSArray class]]) {
        entries = json[@"app_infos"];
        page.totalCount = ZKIntegerValue(json[@"total_count"]);
        page.pageNumber = ZKIntegerValue(json[@"current_page_num"]);
        page.pageSize   = ZKIntegerValue(json[@"per_page_size"]);
    } else {
        NSDictionary *data = [json[@"data"] isKindOfClass:[NSDictionary class]] ? json[@"data"] : @{};
        if ([data[@"entries"] isKindOfClass:[NSArray class]]) {
            entries = data[@"entries"];
        }
        NSDictionary *pagination = [data[@"pagination"] isKindOfClass:[NSDictionary class]] ? data[@"pagination"] : @{};
        page.totalCount = ZKIntegerValue(pagination[@"entryCount"]);
        page.pageNumber = ZKIntegerValue(pagination[@"page"]);
        page.pageSize   = ZKIntegerValue(pagination[@"pageSize"]);
    }

    NSMutableArray<ZKMinipInfo *> *infos = [NSMutableArray arrayWithCapacity:entries.count];
    for (id entry in entries) {
        ZKMinipInfo *info = [ZKMinipInfo fromCloudJSON:entry];
        if (info) {
            [infos addObject:info];
        }
    }
    page.appInfos = infos;
    return page;
}

@end
