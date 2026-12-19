class CloudinaryUploadSignature {
  final String cloudName;
  final String apiKey;
  final String uploadUrl;
  final int timestamp;
  final String signature;
  final String publicId;
  final String assetFolder;
  final String allowedFormats;
  final bool overwrite;

  const CloudinaryUploadSignature({
    required this.cloudName,
    required this.apiKey,
    required this.uploadUrl,
    required this.timestamp,
    required this.signature,
    required this.publicId,
    required this.allowedFormats,
    required this.overwrite,
    required this.assetFolder,
  });

  factory CloudinaryUploadSignature.fromJson(Map<String, dynamic> json) {
    return CloudinaryUploadSignature(
      cloudName: json['cloudName'] as String,
      apiKey: json['apiKey'] as String,
      uploadUrl: json['uploadUrl'] as String,
      timestamp: (json['timestamp'] as num).toInt(),
      signature: json['signature'] as String,
      publicId: json['publicId'] as String,
      allowedFormats: json['allowedFormats'] as String,
      overwrite: json['overwrite'] as bool,
      assetFolder: json['assetFolder'] as String,
    );
  }
}
