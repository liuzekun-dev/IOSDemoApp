//
//  MinipInfo.h
//  ZekunDemo
//
//  小程序数据模型。
//
//  设计说明：公有云与私有云返回的字段名不同（app_id / mappId、package / packageInfo），
//  这里统一成一套模型 + 一个 from JSON 的转换入口，上层不再关心后端是哪种。
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

#pragma mark - 包体

@interface ZKMinipPackage : NSObject

@property (nonatomic, copy, nullable) NSString *packageId;
@property (nonatomic, copy, nullable) NSString *url;        ///< 包下载地址
@property (nonatomic, assign) NSInteger size;               ///< 字节
@property (nonatomic, copy, nullable) NSString *digest;     ///< 摘要，可空
@property (nonatomic, assign) NSInteger fileType;           ///< 主包/子包
@property (nonatomic, copy, nullable) NSString *root;       ///< 子包根目录

@end

#pragma mark - 基础库版本

@interface ZKBaseLibraryVersion : NSObject

@property (nonatomic, copy, nullable) NSString *versionName;  ///< <major>.<minor>.<point>
@property (nonatomic, assign) NSInteger versionCode;

@end

#pragma mark - 小程序信息

@interface ZKMinipInfo : NSObject

@property (nonatomic, copy, nullable) NSString *appId;
@property (nonatomic, copy, nullable) NSString *appName;
@property (nonatomic, copy, nullable) NSString *appSlogan;
@property (nonatomic, copy, nullable) NSString *appLogo;
@property (nonatomic, copy, nullable) NSString *appDesc;
@property (nonatomic, copy, nullable) NSString *version;      ///< 发布版本号
@property (nonatomic, copy, nullable) NSString *instanceId;   ///< 实例 ID，版本唯一标识
@property (nonatomic, assign) NSInteger serviceStatus;        ///< 0 正常 / 1 维护 / 2 故障 / 3 其他

@property (nonatomic, strong, nullable) ZKBaseLibraryVersion *minBaseLibrary;
@property (nonatomic, strong, nullable) ZKMinipPackage *package;

/// 序列化为可存入 NSUserDefaults 的字典（用于"最近打开"）。
- (NSDictionary *)dictionaryRepresentation;

/// 从序列化字典还原。
+ (nullable instancetype)fromDictionary:(NSDictionary *)dictionary;

/// 从后端 JSON 还原；自动识别公有云/私有云两套字段名。
+ (nullable instancetype)fromCloudJSON:(NSDictionary *)json;

@end

#pragma mark - 分页结果

@interface ZKMinipPage : NSObject

@property (nonatomic, assign) NSInteger totalCount;
@property (nonatomic, assign) NSInteger pageNumber;
@property (nonatomic, assign) NSInteger pageSize;
@property (nonatomic, strong) NSArray<ZKMinipInfo *> *appInfos;

@end

NS_ASSUME_NONNULL_END
