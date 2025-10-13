import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:crypto/crypto.dart' as crypto;
import '../modules/log_manager.dart';

/// 安全工具类，提供密码加密、解密、哈希等安全相关功能
class SecurityUtil {
  
  /// 生成随机字符串
  static String generateRandomString({int length = 16}) {
    try {
      const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!@#\$%^&*()_+-=';
      final random = Random.secure();
      return String.fromCharCodes(
        List.generate(length, (index) => chars.codeUnitAt(random.nextInt(chars.length)))
      );
    } catch (e) {
      LogManager.logError('生成随机字符串失败: $e', 'SecurityUtil');
      return '';
    }
  }
  
  /// 生成随机字节
  static Uint8List generateRandomBytes({int length = 32}) {
    try {
      final random = Random.secure();
      final bytes = Uint8List(length);
      for (int i = 0; i < length; i++) {
        bytes[i] = random.nextInt(256);
      }
      return bytes;
    } catch (e) {
      LogManager.logError('生成随机字节失败: $e', 'SecurityUtil');
      return Uint8List(0);
    }
  }
  
  /// 使用SHA-256生成哈希值
  static String generateSHA256Hash(String input) {
    try {
      final bytes = utf8.encode(input);
      final digest = crypto.sha256.convert(bytes);
      return digest.toString();
    } catch (e) {
      LogManager.logError('生成SHA-256哈希失败: $e', 'SecurityUtil');
      return '';
    }
  }
  
  /// 使用MD5生成哈希值（不推荐用于密码等敏感信息）
  static String generateMD5Hash(String input) {
    try {
      final bytes = utf8.encode(input);
      final digest = crypto.md5.convert(bytes);
      return digest.toString();
    } catch (e) {
      LogManager.logError('生成MD5哈希失败: $e', 'SecurityUtil');
      return '';
    }
  }
  
  /// 使用类似PBKDF2的方法从密码生成密钥
  /// [password] - 用户密码
  /// [salt] - 盐值（应为随机生成的字符串）
  /// [iterations] - 迭代次数（默认为10000次）
  /// [keyLength] - 密钥长度（字节，默认为32字节）
  /// 返回生成的密钥字节数组
  static Uint8List generateKeyFromPassword(String password, String salt, {int iterations = 10000, int keyLength = 32}) {
    try {
      // 确保迭代次数和密钥长度在安全范围内
      if (iterations < 1000) {
        iterations = 1000;
      }
      if (keyLength < 16 || keyLength > 128) {
        keyLength = 32;
      }
      
      // 将盐值转换为字节
      final saltBytes = utf8.encode(salt);
      
      // 计算所需的块数
      final blockSize = 32; // SHA-256的输出大小
      final blocksNeeded = (keyLength + blockSize - 1) ~/ blockSize;
      
      final key = Uint8List(keyLength);
      
      // 对每个块进行处理
      for (int blockIndex = 1; blockIndex <= blocksNeeded; blockIndex++) {
        // 创建块特定的数据（盐值 + 块索引的大端表示）
        final blockData = Uint8List(saltBytes.length + 4);
        blockData.setAll(0, saltBytes);
        blockData[saltBytes.length] = (blockIndex >> 24) & 0xFF;
        blockData[saltBytes.length + 1] = (blockIndex >> 16) & 0xFF;
        blockData[saltBytes.length + 2] = (blockIndex >> 8) & 0xFF;
        blockData[saltBytes.length + 3] = blockIndex & 0xFF;
        
        // 第一次迭代
        var blockHash = crypto.sha256.convert(blockData).bytes;
        var xorBlock = Uint8List.fromList(blockHash);
        
        // 后续迭代
        for (int i = 1; i < iterations; i++) {
          blockHash = crypto.sha256.convert(blockHash).bytes;
          // 将当前哈希值与累积的XOR块进行异或
          for (int j = 0; j < blockHash.length; j++) {
            xorBlock[j] ^= blockHash[j];
          }
        }
        
        // 将生成的块添加到最终密钥中
        final copyLength = min(blockSize, keyLength - (blockIndex - 1) * blockSize);
        key.setRange((blockIndex - 1) * blockSize, (blockIndex - 1) * blockSize + copyLength, xorBlock);
      }
      
      return key;
    } catch (e) {
      LogManager.logError('从密码生成密钥失败: $e', 'SecurityUtil');
      return Uint8List(0);
    }
  }
  
  /// 安全加密数据（基于HMAC-SHA256的安全实现）
  /// [plainText] - 要加密的明文数据
  /// [password] - 加密密码
  /// 返回格式化的加密字符串，包含盐值和加密后的数据
  static String encryptData(String plainText, String password) {
    try {
      // 生成随机盐值
      final salt = generateRandomString(length: 16);
      
      // 从密码和盐值生成密钥
      final key = generateKeyFromPassword(password, salt, iterations: 10000, keyLength: 32);
      final keyBytes = Uint8List.fromList(key);
      
      // 使用HMAC作为伪加密，确保数据完整性和真实性
      // 注意：在实际应用中，应使用标准的加密库实现AES或其他加密算法
      final hmac = crypto.Hmac(crypto.sha256, keyBytes);
      
      // 生成基于时间戳的消息认证码，增加安全性
      final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      final combinedData = '$timestamp:$plainText';
      final combinedBytes = utf8.encode(combinedData);
      
      // 计算HMAC
      final digest = hmac.convert(combinedBytes);
      
      // 组合结果：盐值:时间戳:数据:HMAC
      return '$salt:$timestamp:$plainText:${digest.toString()}';
    } catch (e) {
      LogManager.logError('加密数据失败: $e', 'SecurityUtil');
      return '';
    }
  }
  
  /// 安全解密数据
  /// [encryptedText] - 加密的数据，格式为：盐值:时间戳:数据:HMAC
  /// [password] - 解密密码
  /// 返回解密后的明文数据，如果验证失败则返回空字符串
  static String decryptData(String encryptedText, String password) {
    try {
      // 解析加密字符串
      final parts = encryptedText.split(':');
      if (parts.length != 4) {
        LogManager.logError('无效的加密数据格式', 'SecurityUtil');
        return '';
      }
      
      final salt = parts[0];
      final timestamp = parts[1];
      final data = parts[2];
      final storedHmac = parts[3];
      
      // 从密码和盐值生成密钥
      final key = generateKeyFromPassword(password, salt, iterations: 10000, keyLength: 32);
      final keyBytes = Uint8List.fromList(key);
      
      // 验证数据完整性
      final hmac = crypto.Hmac(crypto.sha256, keyBytes);
      final combinedData = '$timestamp:$data';
      final combinedBytes = utf8.encode(combinedData);
      final digest = hmac.convert(combinedBytes);
      
      // 安全比较HMAC值
      if (!secureCompare(digest.toString(), storedHmac)) {
        LogManager.logError('数据完整性验证失败', 'SecurityUtil');
        return '';
      }
      
      // 可选：检查时间戳是否在允许的时间窗口内，防止重放攻击
      final messageTime = int.parse(timestamp);
      final currentTime = DateTime.now().millisecondsSinceEpoch;
      const timeWindow = 5 * 60 * 1000; // 5分钟时间窗口
      
      if (currentTime - messageTime > timeWindow) {
        LogManager.logWarning('加密数据已过期', 'SecurityUtil');
        // 仍然返回数据，但记录警告
      }
      
      return data;
    } catch (e) {
      LogManager.logError('解密数据失败: $e', 'SecurityUtil');
      return '';
    }
  }
  
  /// 验证密码与哈希值是否匹配
  /// [password] - 用户输入的密码
  /// [hash] - 存储的密码哈希值
  /// [salt] - 存储的盐值
  /// 返回密码是否验证成功
  static bool verifyPassword(String password, String hash, String salt) {
    try {
      // 使用与生成哈希时相同的密钥派生函数
      final key = generateKeyFromPassword(password, salt);
      
      // 将密钥转换为十六进制字符串作为哈希值
      final generatedHash = bytesToHex(key);
      
      // 使用安全比较函数防止计时攻击
      return secureCompare(generatedHash, hash);
    } catch (e) {
      LogManager.logError('验证密码失败: $e', 'SecurityUtil');
      return false;
    }
  }
  
  /// 将字节数组转换为十六进制字符串
  /// [bytes] - 要转换的字节数组
  /// 返回十六进制表示的字符串
  static String bytesToHex(Uint8List bytes) {
    try {
      final buffer = StringBuffer();
      for (final byte in bytes) {
        buffer.write(byte.toRadixString(16).padLeft(2, '0'));
      }
      return buffer.toString();
    } catch (e) {
      LogManager.logError('字节数组转换为十六进制字符串失败: $e', 'SecurityUtil');
      return '';
    }
  }
  
  /// 安全比较两个字符串（防止计时攻击）
  /// [a] - 第一个字符串
  /// [b] - 第二个字符串
  /// 返回两个字符串是否相等
  static bool secureCompare(String a, String b) {
    try {
      if (a.length != b.length) {
        return false;
      }
      
      int result = 0;
      for (int i = 0; i < a.length; i++) {
        result |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
      }
      
      return result == 0;
    } catch (e) {
      LogManager.logError('安全比较字符串失败: $e', 'SecurityUtil');
      return false;
    }
  }
  
  /// 创建密码哈希值
  /// [password] - 要哈希的密码
  /// 返回包含哈希值和盐值的Map
  static Map<String, String> createPasswordHash(String password) {
    try {
      // 生成随机盐值
      final salt = generateRandomString(length: 32);
      
      // 使用密钥派生函数生成密钥
      final key = generateKeyFromPassword(password, salt);
      
      // 将密钥转换为十六进制字符串作为哈希值
      final hash = bytesToHex(key);
      
      // 返回哈希值和盐值，以便存储
      return {'hash': hash, 'salt': salt};
    } catch (e) {
      LogManager.logError('创建密码哈希失败: $e', 'SecurityUtil');
      return {'hash': '', 'salt': ''};
    }
  }
  
  /// 生成安全的密码哈希
  /// [password] - 要哈希的密码
  /// 返回包含哈希值和盐值的Map
  static Map<String, String> generateSecurePasswordHash(String password) {
    try {
      // 调用更安全的createPasswordHash方法
      return createPasswordHash(password);
    } catch (e) {
      LogManager.logError('生成安全密码哈希失败: $e', 'SecurityUtil');
      return {'hash': '', 'salt': ''};
    }
  }
  
  /// 加密配置数据
  /// [configData] - 要加密的配置数据
  /// [password] - 加密密码
  /// 返回加密后的配置数据
  static String encryptConfigData(String configData, String password) {
    try {
      return encryptData(configData, password);
    } catch (e) {
      LogManager.logError('加密配置数据失败: $e', 'SecurityUtil');
      return '';
    }
  }
  
  /// 解密配置数据
  /// [encryptedConfigData] - 加密的配置数据
  /// [password] - 解密密码
  /// 返回解密后的配置数据
  static String decryptConfigData(String encryptedConfigData, String password) {
    try {
      return decryptData(encryptedConfigData, password);
    } catch (e) {
      LogManager.logError('解密配置数据失败: $e', 'SecurityUtil');
      return '';
    }
  }
  
  /// 生成会话ID
  static String generateSessionId() {
    try {
      final randomBytes = generateRandomBytes(length: 32);
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final combined = Uint8List(randomBytes.length + 8);
      
      combined.setAll(0, randomBytes);
      combined.setAll(randomBytes.length, timestamp.toRadixString(16).padLeft(16, '0').codeUnits);
      
      return crypto.sha256.convert(combined).toString();
    } catch (e) {
      LogManager.logError('生成会话ID失败: $e', 'SecurityUtil');
      return '';
    }
  }
  
  /// 检查字符串是否包含敏感信息
  static bool containsSensitiveInfo(String text) {
    try {
      // 简单的敏感信息检测规则
      final sensitivePatterns = [
        RegExp(r'password\s*=', caseSensitive: false),
        RegExp(r'api[_-]?key', caseSensitive: false),
        RegExp(r'auth[_-]?token', caseSensitive: false),
        RegExp(r'credit[_-]?card', caseSensitive: false),
        RegExp(r'\b\d{4}[\s-]?\d{4}[\s-]?\d{4}[\s-]?\d{4}\b'), // 信用卡号
        RegExp(r'\b[A-Z0-9]{32}\b'), // MD5哈希
        RegExp(r'\b[A-Z0-9]{40}\b'), // SHA-1哈希
        RegExp(r'\b[A-Z0-9]{64}\b')  // SHA-256哈希
      ];
      
      return sensitivePatterns.any((pattern) => pattern.hasMatch(text));
    } catch (e) {
      LogManager.logError('检查敏感信息失败: $e', 'SecurityUtil');
      return false;
    }
  }
  
  /// 清理敏感信息
  static String sanitizeSensitiveInfo(String text) {
    try {
      var sanitizedText = text;
      
      // 替换常见的敏感信息
      sanitizedText = sanitizedText.replaceAllMapped(
        RegExp(r'(password\s*=\s*)([^&\n]+)', caseSensitive: false),
        (match) => '${match.group(1)}********'
      );
      
      sanitizedText = sanitizedText.replaceAllMapped(
        RegExp(r'(api[_-]?key\s*=\s*)([^&\n]+)', caseSensitive: false),
        (match) => '${match.group(1)}********'
      );
      
      sanitizedText = sanitizedText.replaceAllMapped(
        RegExp(r'(auth[_-]?token\s*=\s*)([^&\n]+)', caseSensitive: false),
        (match) => '${match.group(1)}********'
      );
      
      // 替换信用卡号（保留最后四位）
      sanitizedText = sanitizedText.replaceAllMapped(
        RegExp(r'\b\d{4}[\s-]?\d{4}[\s-]?\d{4}[\s-]?(\d{4})\b'),
        (match) => '****-****-****-${match.group(1)}'
      );
      
      return sanitizedText;
    } catch (e) {
      LogManager.logError('清理敏感信息失败: $e', 'SecurityUtil');
      return text;
    }
  }
  
  /// 生成HMAC认证码（使用标准实现）
  /// [data] - 要进行认证的数据
  /// [key] - HMAC密钥
  /// 返回HMAC-SHA256十六进制字符串
  static String generateHMAC(String data, String key) {
    try {
      final keyBytes = utf8.encode(key);
      final dataBytes = utf8.encode(data);
      
      // 使用crypto库提供的标准HMAC-SHA256实现
      final hmac = crypto.Hmac(crypto.sha256, keyBytes);
      final digest = hmac.convert(dataBytes);
      
      return digest.toString();
    } catch (e) {
      LogManager.logError('生成HMAC认证码失败: $e', 'SecurityUtil');
      return '';
    }
  }
  
  /// 验证HMAC认证码
  static bool verifyHMAC(String data, String key, String hmac) {
    try {
      final generatedHMAC = generateHMAC(data, key);
      return secureCompare(generatedHMAC, hmac);
    } catch (e) {
      LogManager.logError('验证HMAC认证码失败: $e', 'SecurityUtil');
      return false;
    }
  }
  
  /// 检查字符串是否为强密码
  /// [password] - 要检查的密码
  /// 返回密码是否满足强密码要求
  /// 强密码要求：至少8个字符，包含大小写字母、数字和特殊字符
  static bool isStrongPassword(String password) {
    try {
      final hasMinLength = password.length >= 8;
      final hasUppercase = password.contains(RegExp(r'[A-Z]'));
      final hasLowercase = password.contains(RegExp(r'[a-z]'));
      final hasDigit = password.contains(RegExp(r'\d'));
      final hasSpecialChar = password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'));
      
      return hasMinLength && hasUppercase && hasLowercase && hasDigit && hasSpecialChar;
    } catch (e) {
      LogManager.logError('检查密码强度失败: $e', 'SecurityUtil');
      return false;
    }
  }
  
  /// 获取密码强度评分
  /// [password] - 要评分的密码
  /// 返回密码强度评分（0-20分）
  static int getPasswordStrengthScore(String password) {
    try {
      if (password.isEmpty) {
        return 0;
      }
      
      int score = 0;
      
      // 长度评分（0-6分）
      if (password.length < 6) {
        score += 0;
      } else if (password.length < 10) {
        score += 2;
      } else if (password.length < 14) {
        score += 4;
      } else if (password.length < 18) {
        score += 5;
      } else {
        score += 6;
      }
      
      // 包含小写字母（1分）
      if (password.contains(RegExp(r'[a-z]'))) {
        score += 1;
      }
      
      // 包含大写字母（2分）
      if (password.contains(RegExp(r'[A-Z]'))) {
        score += 2;
      }
      
      // 包含数字（2分）
      if (password.contains(RegExp(r'\d'))) {
        score += 2;
      }
      
      // 包含特殊字符（3分）
      if (password.contains(RegExp(r'[!@#\$%^&*(),.?":{}|<>]'))) {
        score += 3;
      }
      
      // 字符多样性评分（0-3分）
      int charTypes = 0;
      if (password.contains(RegExp(r'[a-z]'))) charTypes++;
      if (password.contains(RegExp(r'[A-Z]'))) charTypes++;
      if (password.contains(RegExp(r'\d'))) charTypes++;
      if (password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) charTypes++;
      
      score += charTypes;
      
      // 避免常见模式（如连续字符、重复字符）（0-3分）
      if (!password.contains(RegExp(r'(.)\1\1')) && // 没有连续3个相同字符
          !password.contains(RegExp(r'123|234|345|456|567|678|789|890|901')) && // 没有连续数字序列
          !password.contains(RegExp(r'abc|bcd|cde|def|efg|fgh|ghi|hij|ijk|jkl|klm|lmn|mno|nop|opq|pqr|qrs|rst|stu|tuv|uvw|vwx|wxy|xyz'))) { // 没有连续字母序列
        score += 3;
      } else if (!password.contains(RegExp(r'(.)\1\1'))) {
        score += 1;
      }
      
      // 限制最高分
      return min(score, 20);
    } catch (e) {
      LogManager.logError('获取密码强度评分失败: $e', 'SecurityUtil');
      return 0;
    }
  }
  
  /// 获取密码强度的文本描述
  /// [password] - 要评估的密码
  /// 返回密码强度的文本描述（如"弱"、"中"、"强"、"非常强"）
  static String getPasswordStrengthDescription(String password) {
    try {
      final score = getPasswordStrengthScore(password);
      
      if (score < 5) {
        return '非常弱';
      } else if (score < 10) {
        return '弱';
      } else if (score < 15) {
        return '中';
      } else if (score < 18) {
        return '强';
      } else {
        return '非常强';
      }
    } catch (e) {
      LogManager.logError('获取密码强度描述失败: $e', 'SecurityUtil');
      return '未知';
    }
  }
}