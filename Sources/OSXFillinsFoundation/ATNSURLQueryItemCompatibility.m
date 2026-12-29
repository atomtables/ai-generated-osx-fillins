#import "ATNSURLQueryItemCompatibility.h"

@implementation NSURLQueryItem

+ (BOOL)supportsSecureCoding
{
    return YES;
}

+ (instancetype)queryItemWithName:(NSString *)name value:(NSString *)value
{
    return [[self alloc] initWithName:name value:value];
}

- (instancetype)initWithName:(NSString *)name value:(NSString *)value
{
    self = [super init];
    if (self != nil) {
        _name = [name copy] ?: @"";
        _value = [value copy];
    }
    return self;
}

- (instancetype)initWithCoder:(NSCoder *)coder
{
    NSString *name = [coder decodeObjectOfClass:[NSString class] forKey:@"NS.name"];
    NSString *value = [coder decodeObjectOfClass:[NSString class] forKey:@"NS.value"];
    return [self initWithName:name value:value];
}

- (void)encodeWithCoder:(NSCoder *)coder
{
    [coder encodeObject:_name forKey:@"NS.name"];
    if (_value != nil) {
        [coder encodeObject:_value forKey:@"NS.value"];
    }
}

- (id)copyWithZone:(NSZone *)zone
{
    (void)zone;
    return self; /* Immutable */
}

- (BOOL)isEqual:(id)object
{
    if (self == object) {
        return YES;
    }
    if (![object isKindOfClass:[NSURLQueryItem class]]) {
        return NO;
    }
    NSURLQueryItem *other = (NSURLQueryItem *)object;
    BOOL namesMatch = (_name == other->_name) || [_name isEqualToString:other->_name];
    BOOL valuesMatch = (_value == other->_value) || [_value isEqualToString:other->_value];
    return namesMatch && valuesMatch;
}

- (NSUInteger)hash
{
    return [_name hash] ^ [_value hash];
}

- (NSString *)description
{
    if (_value != nil) {
        return [NSString stringWithFormat:@"<NSURLQueryItem %p> {name = %@, value = %@}", self, _name, _value];
    }
    return [NSString stringWithFormat:@"<NSURLQueryItem %p> {name = %@, value = (null)}", self, _name];
}

@end

static NSString *ATPercentDecodeQueryComponent(NSString *component)
{
    if (component == nil) {
        return nil;
    }
    return [component stringByReplacingPercentEscapesUsingEncoding:NSUTF8StringEncoding] ?: component;
}

static NSString *ATPercentEncodeQueryComponent(NSString *component)
{
    if (component == nil) {
        return @"";
    }
    /* RFC 3986 query allowed characters minus delimiters &, =, +, ;, # */
    static NSCharacterSet *allowedSet = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSMutableCharacterSet *set = [[NSCharacterSet URLQueryAllowedCharacterSet] mutableCopy];
        [set removeCharactersInString:@"&=+;#"];
        allowedSet = [set copy];
    });
    return [component stringByAddingPercentEncodingWithAllowedCharacters:allowedSet] ?: component;
}

@implementation NSURLComponents (ATOSXFillins)

- (NSString *)string
{
    return [[self URL] absoluteString];
}

- (NSArray *)queryItems
{
    NSString *query = [self percentEncodedQuery];
    if (query == nil) {
        return nil;
    }
    if ([query length] == 0) {
        return @[];
    }
    NSArray *pairs = [query componentsSeparatedByString:@"&"];
    NSMutableArray *items = [NSMutableArray arrayWithCapacity:[pairs count]];
    for (NSString *pair in pairs) {
        NSRange eq = [pair rangeOfString:@"="];
        if (eq.location == NSNotFound) {
            [items addObject:[NSURLQueryItem queryItemWithName:ATPercentDecodeQueryComponent(pair)
                                                         value:nil]];
        } else {
            NSString *name = [pair substringToIndex:eq.location];
            NSString *val = [pair substringFromIndex:eq.location + 1];
            [items addObject:[NSURLQueryItem queryItemWithName:ATPercentDecodeQueryComponent(name)
                                                         value:ATPercentDecodeQueryComponent(val)]];
        }
    }
    return items;
}

- (void)setQueryItems:(NSArray *)queryItems
{
    if (queryItems == nil) {
        [self setPercentEncodedQuery:nil];
        return;
    }
    NSMutableArray *pairs = [NSMutableArray arrayWithCapacity:[queryItems count]];
    for (NSURLQueryItem *item in queryItems) {
        NSString *encodedName = ATPercentEncodeQueryComponent([item name]);
        if ([item value] != nil) {
            NSString *encodedValue = ATPercentEncodeQueryComponent([item value]);
            [pairs addObject:[NSString stringWithFormat:@"%@=%@", encodedName, encodedValue]];
        } else {
            [pairs addObject:encodedName];
        }
    }
    [self setPercentEncodedQuery:[pairs componentsJoinedByString:@"&"]];
}

@end
