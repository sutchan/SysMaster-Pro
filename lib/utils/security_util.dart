import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';
import 'package:pointycastle/export.dart';
import '../modules/log_manager.dart';

/// 安全工具类，提供密码加密、解密、哈希等安全相关功能
class SecurityUtil {
  // AES加密参数
  static const String _algorithm = 'AES';
  static const String _blockMode = 'CBC';
  static const String _padding = 'PKCS7';
  static const int _keySize = 32; // 256位密钥
  static const int _ivSize = 16; // 128位IV
  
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
      final digest = sha256.convert(bytes);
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
      final digest = md5.convert(bytes);
      return digest.toString();
    } catch (e) {
      LogManager.logError('生成MD5哈希失败: $e', 'SecurityUtil');
      return '';
    }
  }
  
  /// 使用PBKDF2生成密钥
  /// 从密码生成密钥
  /// [password] - 用户密码
  /// [salt] - 盐值
  /// [iterations] - 迭代次数
  /// [keyLength] - 密钥长度（字节）
  static Uint8List generateKeyFromPassword(String password, String salt, {int iterations = 10000, int keyLength = 32}) {
    try {
      final params = Pbkdf2Parameters(
        Uint8List.fromList(utf8.encode(salt)),
        iterations,
        keyLength
      );
      final keyDerivator = PBKDF2KeyDerivator(HMac(SHA256Digest(), 64));
      keyDerivator.init(params);
      return keyDerivator.process(Uint8List.fromList(utf8.encode(password)));
    } catch (e) {
      LogManager.logError('从密码生成密钥失败: $e', 'SecurityUtil');
      return Uint8List(0);
    }
  }
  
  /// AES加密（CBC模式，PKCS7填充）
  static String encryptAES(String plainText, String password) {
    try {
      // 生成随机盐和IV
      final salt = generateRandomString(length: 16);
      final iv = generateRandomBytes(length: _ivSize);
      
      // 从密码生成密钥
      final key = generateKeyFromPassword(password, salt, keyLength: _keySize);
      
      // 设置加密参数
      final params = ParametersWithIV(KeyParameter(key), iv);
      final cipher = PaddedBlockCipher('$_algorithm-$_blockMode-$_padding')
        ..init(true, params);
      
      // 加密数据
      final plainTextBytes = utf8.encode(plainText);
      final encryptedBytes = cipher.process(plainTextBytes);
      
      // 组合盐、IV和加密数据，并进行Base64编码
      final resultBytes = Uint8List(salt.length + iv.length + encryptedBytes.length);
      resultBytes.setAll(0, utf8.encode(salt));
      resultBytes.setAll(salt.length, iv);
      resultBytes.setAll(salt.length + iv.length, encryptedBytes);
      
      return base64.encode(resultBytes);
    } catch (e) {
      LogManager.logError('AES加密失败: $e', 'SecurityUtil');
      return '';
    }
  }
  
  /// AES解密（CBC模式，PKCS7填充）
  static String decryptAES(String encryptedText, String password) {
    try {
      // Base64解码
      final encryptedBytes = base64.decode(encryptedText);
      
      // 提取盐、IV和加密数据
      const saltLength = 16;
      final salt = utf8.decode(encryptedBytes.sublist(0, saltLength));
      final iv = encryptedBytes.sublist(saltLength, saltLength + _ivSize);
      final cipherText = encryptedBytes.sublist(saltLength + _ivSize);
      
      // 从密码生成密钥
      final key = generateKeyFromPassword(password, salt, keyLength: _keySize);
      
      // 设置解密参数
      final params = ParametersWithIV(KeyParameter(key), iv);
      final cipher = PaddedBlockCipher('$_algorithm-$_blockMode-$_padding')
        ..init(false, params);
      
      // 解密数据
      final decryptedBytes = cipher.process(cipherText);
      
      return utf8.decode(decryptedBytes);
    } catch (e) {
      LogManager.logError('AES解密失败: $e', 'SecurityUtil');
      return '';
    }
  }
  
  /// 验证密码与哈希值是否匹配
  static bool verifyPassword(String password, String hash, String salt) {
    try {
      final generatedHash = generateSHA256Hash(password + salt);
      return generatedHash == hash;
    } catch (e) {
      LogManager.logError('验证密码失败: $e', 'SecurityUtil');
      return false;
    }
  }
  
  /// 安全比较两个字符串（防止计时攻击）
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
  
  /// 生成安全的密码哈希
  static Map<String, String> generateSecurePasswordHash(String password) {
    try {
      final salt = generateRandomString(length: 32);
      final hash = generateSHA256Hash(password + salt);
      
      return {
        'hash': hash,
        'salt': salt
      };
    } catch (e) {
      LogManager.logError('生成安全密码哈希失败: $e', 'SecurityUtil');
      return {
        'hash': '',
        'salt': ''
      };
    }
  }
  
  /// 加密配置数据
  static String encryptConfigData(String configData, String password) {
    try {
      return encryptAES(configData, password);
    } catch (e) {
      LogManager.logError('加密配置数据失败: $e', 'SecurityUtil');
      return '';
    }
  }
  
  /// 解密配置数据
  static String decryptConfigData(String encryptedConfigData, String password) {
    try {
      return decryptAES(encryptedConfigData, password);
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
      
      return sha256.convert(combined).toString();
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
  
  /// 生成HMAC认证码
  static String generateHMAC(String data, String key) {
    try {
      final hmac = Hmac(sha256, utf8.encode(key));
      final digest = hmac.convert(utf8.encode(data));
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
  static bool isStrongPassword(String password) {
    try {
      // 强密码规则：至少8个字符，包含大小写字母、数字和特殊字符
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
  static int getPasswordStrengthScore(String password) {
    try {
      int score = 0;
      
      // 长度评分
      if (password.length < 6) score += 0;
      else if (password.length < 10) score += 2;
      else if (password.length < 14) score += 3;
      else score += 5;
      
      // 包含小写字母
      if (password.contains(RegExp(r'[a-z]'))) score += 1;
      
      // 包含大写字母
      if (password.contains(RegExp(r'[A-Z]'))) score += 2;
      
      // 包含数字
      if (password.contains(RegExp(r'\d'))) score += 2;
      
      // 包含特殊字符
      if (password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) score += 3;
      
      // 密码复杂度额外加分
      if (password.contains(RegExp(r'[a-z]')) &&
          password.contains(RegExp(r'[A-Z]')) &&
          password.contains(RegExp(r'\d')) &&
          password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
        score += 3;
      }
      
      // 限制最高分
      return min(score, 15);
    } catch (e) {
      LogManager.logError('获取密码强度评分失败: $e', 'SecurityUtil');
      return 0;
    }
  }
}