package com.younger.ys.constant;

import java.util.List;
import java.util.regex.Pattern;

/**
 * @ClassName： StorageConstant
 * @Author: aoyu
 * @Date: 2026-10-19 18:30
 * @Description: 对象存储域常量：键规范正则、S3 协议错误码、异常提示模板，供存储门面及各业务模块统一引用
 */

public final class StorageConstant {

    /**
     * 常量类，禁止实例化。
     */
    private StorageConstant() {
    }

    /** 对象键分层分隔符 */
    public static final String KEY_SEPARATOR = "/";

    /** 扩展名起始点号 */
    public static final String EXT_SEPARATOR = ".";

    /** 上传摘要算法：SHA-256 */
    public static final String HASH_ALGORITHM = "SHA-256";

    /** S3 协议错误码：对象不存在 */
    public static final String S3_ERROR_NO_SUCH_KEY = "NoSuchKey";

    /** 业务键前缀合法格式：小写字母数字，段间 - 连接、/ 分层（如 user/avatar） */
    public static final Pattern PREFIX_PATTERN = Pattern.compile("^[a-z0-9]+(?:[-/][a-z0-9]+)*$");

    /** 扩展名合法格式：小写字母数字 1~10 位 */
    public static final Pattern EXT_PATTERN = Pattern.compile("^[a-z0-9]{1,10}$");

    /** 上传临时文件名前缀 */
    public static final String TEMP_FILE_PREFIX = "younger-upload-";

    /** 上传临时文件名后缀 */
    public static final String TEMP_FILE_SUFFIX = ".tmp";

    /** 对象键为空提示 */
    public static final String MSG_OBJECT_KEY_BLANK = "对象键不可为空";

    /** 业务键前缀非法提示（拼接前缀值） */
    public static final String MSG_PREFIX_ILLEGAL = "非法的业务键前缀: ";

    /** 摘要算法不可用提示（JDK 环境异常时出现） */
    public static final String MSG_DIGEST_UNAVAILABLE = "SHA-256 摘要算法不可用";

    /** 上传失败提示（拼接业务前缀） */
    public static final String MSG_UPLOAD_FAILED = "对象存储上传失败, prefix=";

    /** 下载失败提示（拼接对象键） */
    public static final String MSG_DOWNLOAD_FAILED = "存储对象下载失败, objectKey=";

    /** 删除失败提示（拼接对象键） */
    public static final String MSG_DELETE_FAILED = "存储对象删除失败, objectKey=";

    /** 存在性检查失败提示（拼接对象键） */
    public static final String MSG_EXISTS_FAILED = "存储对象存在性检查失败, objectKey=";

    /** 预签名地址生成失败提示（拼接对象键） */
    public static final String MSG_PRESIGN_FAILED = "预签名地址生成失败, objectKey=";

    /** 预签名有效期非法提示 */
    public static final String MSG_PRESIGN_TTL_ILLEGAL = "预签名有效期不可为空或非正数";

    /** MinIO 初始化失败提示（拼接桶名） */
    public static final String MSG_MINIO_INIT_FAILED = "MinIO 初始化失败, bucket=";

    /** 公开访问前缀清单：这些前缀下的对象免签名匿名读，公开/受限的权限边界就在这份清单 */
    public static final List<String> PUBLIC_KEY_PREFIXES = List.of(
            "site",       // 站点静态资源：logo、图标、banner
            "news/cover", // 文章配图
            "comment"     // 评论图片
    );

    /** 公开地址模板：{端点}/{桶}/{对象键}，将来接 CDN 只调整实现层拼接 */
    public static final String PUBLIC_URL_TEMPLATE = "%s/%s/%s";

    /** 桶策略资源模板（匿名读单条）：arn:aws:s3:::{桶}/{公开前缀}/* */
    public static final String PUBLIC_POLICY_RESOURCE_TEMPLATE = "\"arn:aws:s3:::%s/%s/*\"";

    /** 桶策略模板：仅对清单前缀放行匿名 s3:GetObject，其余键保持私有 */
    public static final String PUBLIC_POLICY_TEMPLATE = "{\"Version\":\"2012-10-17\",\"Statement\":[{\"Effect\":\"Allow\",\"Principal\":{\"AWS\":[\"*\"]},\"Action\":[\"s3:GetObject\"],\"Resource\":[%s]}]}";

    /** 非公开前缀提示（拼接对象键） */
    public static final String MSG_PUBLIC_PREFIX_ILLEGAL = "对象键不处于公开访问前缀: ";
}
