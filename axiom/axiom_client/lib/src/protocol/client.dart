/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;
import 'dart:typed_data' as _idt;
import 'package:axiom_client/src/protocol/assist/provider_connections.dart'
    as _in1j36wn;
import 'package:axiom_client/src/protocol/assist/visual_match.dart'
    as _i890xzye;
import 'package:axiom_client/src/protocol/greetings/greeting.dart' as _i0pqr1hi;
import 'package:axiom_client/src/protocol/inspection/inspection_answer.dart'
    as _i9zvd1s3;
import 'package:axiom_client/src/protocol/inspection/inspection_catalog.dart'
    as _itxatwub;
import 'package:axiom_client/src/protocol/inspection/inspection_content.dart'
    as _i4f55wfn;
import 'package:axiom_client/src/protocol/inspection/inspection_entry.dart'
    as _ijzi94vn;
import 'package:axiom_client/src/protocol/motion_challenge.dart' as _iek02b69;
import 'package:axiom_client/src/protocol/motion_standing.dart' as _iwyp36nw;
import 'package:axiom_client/src/protocol/reconstruction/reconstruction_job.dart'
    as _i98h0ksx;
import 'package:axiom_client/src/protocol/scan/scan_resolution.dart'
    as _i8e486nk;
import 'package:axiom_client/src/protocol/voice/lot_expiry_answer.dart'
    as _i6j2n82j;
import 'package:axiom_client/src/protocol/workspace/package_observation.dart'
    as _i8fnj3lu;
import 'package:axiom_client/src/protocol/workspace/workspace_event.dart'
    as _ig3g16ho;
import 'package:axiom_client/src/protocol/workspace/workspace_invite_code.dart'
    as _i63ycyz3;
import 'package:axiom_client/src/protocol/workspace/workspace_summary.dart'
    as _idmr1u5f;
import 'package:http/http.dart' as _i85jenna;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'protocol.dart' as _il2as5qe;

/// By extending [EmailOtpIdpBaseEndpoint], the email identity provider
/// endpoints, including the passwordless sign-in with one-time passwords, are
/// made available on the server and enable the corresponding sign-in widget on
/// the client.
///
/// Extend [EmailIdpBaseEndpoint] instead for the password based sign-in only.
/// {@category Endpoint}
class EndpointEmailIdp extends _iaic.EndpointEmailOtpIdpBase {
  EndpointEmailIdp(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'emailIdp';

  /// Starts a passwordless login by sending a one-time password to [email].
  ///
  /// The code is sent whether or not an account is registered for the email.
  /// If none is, verifying the code lets the user create a new account.
  ///
  /// Always returns a login request ID, which must be passed to
  /// [verifyOtpLoginCode] together with the one-time password.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the email is
  ///   not valid.
  /// - [EmailAccountRequestExceptionReason.tooManyAttempts] if too many
  ///   one-time passwords have been requested for the email.
  @override
  _ida.Future<_isc.UuidValue> startOtpLogin({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startOtpLogin',
        {'email': email},
      );

  /// Verifies a one-time password and returns a token to complete the login.
  ///
  /// If [EmailAccountOtpVerificationResult.accountExists] is `true`, pass the
  /// token to [finishOtpLogin] to sign in. Otherwise, have the user accept the
  /// terms (and optionally set a password if
  /// [EmailAccountOtpVerificationResult.allowPassword] is `true`) and pass it
  /// to [finishOtpRegistration] to create the account.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the login request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts to verify the code.
  /// - [EmailAccountRequestExceptionReason.invalid] if no request exists for
  ///   the given [otpLoginRequestId] or [verificationCode] is invalid.
  @override
  _ida.Future<_iaic.EmailAccountOtpVerificationResult> verifyOtpLoginCode({
    required _isc.UuidValue otpLoginRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<_iaic.EmailAccountOtpVerificationResult>(
    'emailIdp',
    'verifyOtpLoginCode',
    {
      'otpLoginRequestId': otpLoginRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a passwordless login for an existing account and returns a new
  /// session.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the login request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [otpLoginToken] is
  ///   invalid or no account exists for the email.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<_iacc.AuthSuccess> finishOtpLogin({
    required String otpLoginToken,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'finishOtpLogin',
    {'otpLoginToken': otpLoginToken},
  );

  /// Completes a passwordless login for an email without an account, by
  /// creating a new auth user with a profile and attaching the verified email
  /// to it.
  ///
  /// Must only be called after the user accepted the terms. The [password] is
  /// optional, and may only be set if
  /// [EmailAccountOtpVerificationResult.allowPassword] was `true`.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the login request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if a password is
  ///   given but not allowed, or it does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [otpLoginToken] is
  ///   invalid or an account already exists for the email.
  ///
  /// Returns a session for the newly created user.
  @override
  _ida.Future<_iacc.AuthSuccess> finishOtpRegistration({
    required String otpLoginToken,
    String? password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'finishOtpRegistration',
    {
      'otpLoginToken': otpLoginToken,
      'password': password,
    },
  );

  /// Logs in the user and returns a new session.
  ///
  /// Throws an [EmailAccountLoginException] in case of errors, with reason:
  /// - [EmailAccountLoginExceptionReason.invalidCredentials] if the email or
  ///   password is incorrect.
  /// - [EmailAccountLoginExceptionReason.tooManyAttempts] if there have been
  ///   too many failed login attempts.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<_iacc.AuthSuccess> login({
    required String email,
    required String password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'login',
    {
      'email': email,
      'password': password,
    },
  );

  /// Starts the registration for a new user account with an email-based login
  /// associated to it.
  ///
  /// Upon successful completion of this method, an email will have been
  /// sent to [email] with a verification link, which the user must open to
  /// complete the registration.
  ///
  /// Returns an account request ID, which can be used to complete the
  /// registration. If the email is already registered, the returned ID will not
  /// be valid.
  ///
  /// Throws an [EmailAccountRequestException] with reason
  /// [EmailAccountRequestExceptionReason.tooManyAttempts] if too many
  /// registrations have been started for [email] within the configured
  /// timeframe.
  @override
  _ida.Future<_isc.UuidValue> startRegistration({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startRegistration',
        {'email': email},
      );

  /// Verifies an account request code and returns a token
  /// that can be used to complete the account creation.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the account request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the password
  ///   does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if no request exists
  ///   for the given [accountRequestId] or [verificationCode] is invalid.
  @override
  _ida.Future<String> verifyRegistrationCode({
    required _isc.UuidValue accountRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<String>(
    'emailIdp',
    'verifyRegistrationCode',
    {
      'accountRequestId': accountRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a new account registration, creating a new auth user with a
  /// profile and attaching the given email account to it.
  ///
  /// Throws an [EmailAccountRequestException] in case of errors, with reason:
  /// - [EmailAccountRequestExceptionReason.expired] if the account request has
  ///   already expired.
  /// - [EmailAccountRequestExceptionReason.policyViolation] if the password
  ///   does not comply with the password policy.
  /// - [EmailAccountRequestExceptionReason.invalid] if the [registrationToken]
  ///   is invalid.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  ///
  /// Returns a session for the newly created user.
  @override
  _ida.Future<_iacc.AuthSuccess> finishRegistration({
    required String registrationToken,
    required String password,
  }) => caller.callServerEndpoint<_iacc.AuthSuccess>(
    'emailIdp',
    'finishRegistration',
    {
      'registrationToken': registrationToken,
      'password': password,
    },
  );

  /// Requests a password reset for [email].
  ///
  /// If the email address is registered, an email with reset instructions will
  /// be send out. If the email is unknown, this method will have no effect.
  ///
  /// Always returns a password reset request ID, which can be used to complete
  /// the reset. If the email is not registered, the returned ID will not be
  /// valid.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts trying to request a password reset.
  ///
  @override
  _ida.Future<_isc.UuidValue> startPasswordReset({required String email}) =>
      caller.callServerEndpoint<_isc.UuidValue>(
        'emailIdp',
        'startPasswordReset',
        {'email': email},
      );

  /// Verifies a password reset code and returns a finishPasswordResetToken
  /// that can be used to finish the password reset.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.expired] if the password reset
  ///   request has already expired.
  /// - [EmailAccountPasswordResetExceptionReason.tooManyAttempts] if the user has
  ///   made too many attempts trying to verify the password reset.
  /// - [EmailAccountPasswordResetExceptionReason.invalid] if no request exists
  ///   for the given [passwordResetRequestId] or [verificationCode] is invalid.
  ///
  /// If multiple steps are required to complete the password reset, this endpoint
  /// should be overridden to return credentials for the next step instead
  /// of the credentials for setting the password.
  @override
  _ida.Future<String> verifyPasswordResetCode({
    required _isc.UuidValue passwordResetRequestId,
    required String verificationCode,
  }) => caller.callServerEndpoint<String>(
    'emailIdp',
    'verifyPasswordResetCode',
    {
      'passwordResetRequestId': passwordResetRequestId,
      'verificationCode': verificationCode,
    },
  );

  /// Completes a password reset request by setting a new password.
  ///
  /// The [verificationCode] returned from [verifyPasswordResetCode] is used to
  /// validate the password reset request.
  ///
  /// Throws an [EmailAccountPasswordResetException] in case of errors, with reason:
  /// - [EmailAccountPasswordResetExceptionReason.expired] if the password reset
  ///   request has already expired.
  /// - [EmailAccountPasswordResetExceptionReason.policyViolation] if the new
  ///   password does not comply with the password policy.
  /// - [EmailAccountPasswordResetExceptionReason.invalid] if no request exists
  ///   for the given [passwordResetRequestId] or [verificationCode] is invalid.
  ///
  /// Throws an [AuthUserBlockedException] if the auth user is blocked.
  @override
  _ida.Future<void> finishPasswordReset({
    required String finishPasswordResetToken,
    required String newPassword,
  }) => caller.callServerEndpoint<void>(
    'emailIdp',
    'finishPasswordReset',
    {
      'finishPasswordResetToken': finishPasswordResetToken,
      'newPassword': newPassword,
    },
  );

  @override
  _ida.Future<bool> hasAccount() => caller.callServerEndpoint<bool>(
    'emailIdp',
    'hasAccount',
    {},
  );
}

/// By extending [RefreshJwtTokensEndpoint], the JWT token refresh endpoint
/// is made available on the server and enables automatic token refresh on the client.
/// {@category Endpoint}
class EndpointJwtRefresh extends _iacc.EndpointRefreshJwtTokens {
  EndpointJwtRefresh(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'jwtRefresh';

  /// Creates a new token pair for the given [refreshToken].
  ///
  /// If [refreshToken] is omitted, cookie-mode web clients fall back to the
  /// configured HttpOnly refresh cookie. When neither source is present this
  /// throws [RefreshTokenNotFoundException], the same public "no usable refresh
  /// credential" exception used for unknown refresh tokens.
  ///
  /// Can throw the following exceptions:
  /// -[RefreshTokenMalformedException]: refresh token is malformed and could
  ///   not be parsed. Not expected to happen for tokens issued by the server.
  /// -[RefreshTokenNotFoundException]: refresh token is unknown to the server.
  ///   Either the token was deleted or generated by a different server.
  /// -[RefreshTokenExpiredException]: refresh token has expired. Will happen
  ///   only if it has not been used within configured `refreshTokenLifetime`.
  /// -[RefreshTokenInvalidSecretException]: refresh token is incorrect, meaning
  ///   it does not refer to the current secret refresh token. This indicates
  ///   either a malfunctioning client or a malicious attempt by someone who has
  ///   obtained the refresh token. In this case the underlying refresh token
  ///   will be deleted, and access to it will expire fully when the last access
  ///   token is elapsed.
  ///
  /// This endpoint is unauthenticated, meaning the client won't include any
  /// authentication information with the call.
  @override
  _ida.Future<_iacc.AuthSuccess> refreshAccessToken({String? refreshToken}) =>
      caller.callServerEndpoint<_iacc.AuthSuccess>(
        'jwtRefresh',
        'refreshAccessToken',
        {'refreshToken': refreshToken},
        authenticated: false,
      );
}

/// {@category Endpoint}
class EndpointAccess extends _isc.EndpointRef {
  EndpointAccess(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'access';

  _ida.Future<bool> status() => caller.callServerEndpoint<bool>(
    'access',
    'status',
    {},
  );

  _ida.Future<bool> request(String email) => caller.callServerEndpoint<bool>(
    'access',
    'request',
    {'email': email},
  );
}

/// Resolves account credentials only on the server. Session logging is disabled
/// so API keys, images and upstream bodies are never recorded in session logs.
/// {@category Endpoint}
class EndpointAssist extends _isc.EndpointRef {
  EndpointAssist(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'assist';

  _ida.Future<void> check(
    String provider,
    String key,
  ) => caller.callServerEndpoint<void>(
    'assist',
    'check',
    {
      'provider': provider,
      'key': key,
    },
  );

  _ida.Future<String> answer(
    String provider,
    String key,
    String context,
    String question,
  ) => caller.callServerEndpoint<String>(
    'assist',
    'answer',
    {
      'provider': provider,
      'key': key,
      'context': context,
      'question': question,
    },
  );

  /// Answers a question about one photograph. The image bytes are sent to
  /// the provider as image data with the question. An empty [key] uses the
  /// signed-in account's saved key, then the configured Gemini fallback.
  _ida.Future<String> answerAboutPhoto(
    String provider,
    String key,
    String context,
    String question,
    _idt.ByteData image,
    String mimeType,
  ) => caller.callServerEndpoint<String>(
    'assist',
    'answerAboutPhoto',
    {
      'provider': provider,
      'key': key,
      'context': context,
      'question': question,
      'image': image,
      'mimeType': mimeType,
    },
  );

  /// A single-use Gemini Live token made from the account or server key, so the
  /// long-lived key never reaches the app. Throws AssistFailure('key') when
  /// the server has no key configured.
  _ida.Future<String> liveToken() => caller.callServerEndpoint<String>(
    'assist',
    'liveToken',
    {},
  );

  _ida.Future<List<_i890xzye.VisualMatch>> searchPhoto(
    String key,
    _idt.ByteData photo,
  ) => caller.callServerEndpoint<List<_i890xzye.VisualMatch>>(
    'assist',
    'searchPhoto',
    {
      'key': key,
      'photo': photo,
    },
  );
}

/// {@category Endpoint}
class EndpointReferenceCatalog extends _isc.EndpointRef {
  EndpointReferenceCatalog(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'referenceCatalog';

  _ida.Future<_itxatwub.InspectionCatalog> read() =>
      caller.callServerEndpoint<_itxatwub.InspectionCatalog>(
        'referenceCatalog',
        'read',
        {},
      );
}

/// {@category Endpoint}
class EndpointInspection extends _isc.EndpointRef {
  EndpointInspection(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'inspection';

  _ida.Future<List<_ijzi94vn.InspectionEntry>> list() =>
      caller.callServerEndpoint<List<_ijzi94vn.InspectionEntry>>(
        'inspection',
        'list',
        {},
      );

  _ida.Future<_ijzi94vn.InspectionEntry> read(String sessionKey) =>
      caller.callServerEndpoint<_ijzi94vn.InspectionEntry>(
        'inspection',
        'read',
        {'sessionKey': sessionKey},
      );

  _ida.Future<_ijzi94vn.InspectionEntry> create(
    _i4f55wfn.InspectionContent content,
  ) => caller.callServerEndpoint<_ijzi94vn.InspectionEntry>(
    'inspection',
    'create',
    {'content': content},
  );

  _ida.Future<_ijzi94vn.InspectionEntry> save(
    String sessionKey,
    int expectedVersion,
    _i4f55wfn.InspectionContent content,
  ) => caller.callServerEndpoint<_ijzi94vn.InspectionEntry>(
    'inspection',
    'save',
    {
      'sessionKey': sessionKey,
      'expectedVersion': expectedVersion,
      'content': content,
    },
  );

  _ida.Future<void> delete(String sessionKey) =>
      caller.callServerEndpoint<void>(
        'inspection',
        'delete',
        {'sessionKey': sessionKey},
      );

  _ida.Future<_i9zvd1s3.InspectionAnswer?> referenceAnswer(
    String sessionKey,
    String question,
    String? componentId,
  ) => caller.callServerEndpoint<_i9zvd1s3.InspectionAnswer?>(
    'inspection',
    'referenceAnswer',
    {
      'sessionKey': sessionKey,
      'question': question,
      'componentId': componentId,
    },
  );
}

/// Answers "which lot expires first?" from stored records only: registry
/// lots for the product, plus package dates a member of one of the
/// caller's workspaces reviewed and confirmed. Nothing is estimated.
/// {@category Endpoint}
class EndpointLots extends _isc.EndpointRef {
  EndpointLots(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'lots';

  _ida.Future<_i6j2n82j.LotExpiryAnswer> expiryOrder(String? gtin) =>
      caller.callServerEndpoint<_i6j2n82j.LotExpiryAnswer>(
        'lots',
        'expiryOrder',
        {'gtin': gtin},
      );
}

/// {@category Endpoint}
class EndpointMotion extends _isc.EndpointRef {
  EndpointMotion(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'motion';

  _ida.Future<_iek02b69.MotionChallenge> start() =>
      caller.callServerEndpoint<_iek02b69.MotionChallenge>(
        'motion',
        'start',
        {},
      );

  _ida.Future<_iwyp36nw.MotionStanding> finish(
    int runId,
    List<int> samples,
  ) => caller.callServerEndpoint<_iwyp36nw.MotionStanding>(
    'motion',
    'finish',
    {
      'runId': runId,
      'samples': samples,
    },
  );
}

/// {@category Endpoint}
class EndpointScoreboard extends _isc.EndpointRef {
  EndpointScoreboard(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'scoreboard';

  _ida.Future<List<_iwyp36nw.MotionStanding>> top() =>
      caller.callServerEndpoint<List<_iwyp36nw.MotionStanding>>(
        'scoreboard',
        'top',
        {},
      );
}

/// Physical packages and their printed-date evidence inside a workspace.
///
/// Every call checks membership on the server. A package is identified by
/// the ID the app generated for it, so a retry after a lost response
/// returns the stored record instead of a second package. Nothing here is
/// confirmed except by [reviewDateObservation], an explicit user action;
/// recognition confidence never approves a date.
/// {@category Endpoint}
class EndpointPackage extends _isc.EndpointRef {
  EndpointPackage(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'package';

  _ida.Future<_i8fnj3lu.PackageObservation> submitDateObservation(
    int workspaceId,
    String packageId,
    DateTime capturedAt,
    String? rawBarcode,
    String? barcodeFormat,
    String? printedText,
    String sourceType,
    String? ocrEngine,
  ) => caller.callServerEndpoint<_i8fnj3lu.PackageObservation>(
    'package',
    'submitDateObservation',
    {
      'workspaceId': workspaceId,
      'packageId': packageId,
      'capturedAt': capturedAt,
      'rawBarcode': rawBarcode,
      'barcodeFormat': barcodeFormat,
      'printedText': printedText,
      'sourceType': sourceType,
      'ocrEngine': ocrEngine,
    },
  );

  /// The only way a date becomes confirmed. [expectedVersion] must match,
  /// so an edit made from an outdated screen is refused. Repeating the same
  /// review is harmless. The original text and candidates are never
  /// changed, and no product-wide or lot-wide date is touched.
  _ida.Future<_i8fnj3lu.PackageObservation> reviewDateObservation(
    int workspaceId,
    int observationId,
    int expectedVersion,
    String dateKind,
    String date,
    String precision,
  ) => caller.callServerEndpoint<_i8fnj3lu.PackageObservation>(
    'package',
    'reviewDateObservation',
    {
      'workspaceId': workspaceId,
      'observationId': observationId,
      'expectedVersion': expectedVersion,
      'dateKind': dateKind,
      'date': date,
      'precision': precision,
    },
  );

  /// Stores the close-up in private storage. Only its author may attach it,
  /// once; members read it through [readCrop].
  _ida.Future<_i8fnj3lu.PackageObservation> uploadCrop(
    int workspaceId,
    int observationId,
    _idt.ByteData image,
  ) => caller.callServerEndpoint<_i8fnj3lu.PackageObservation>(
    'package',
    'uploadCrop',
    {
      'workspaceId': workspaceId,
      'observationId': observationId,
      'image': image,
    },
  );

  _ida.Future<_idt.ByteData?> readCrop(
    int workspaceId,
    int observationId,
  ) => caller.callServerEndpoint<_idt.ByteData?>(
    'package',
    'readCrop',
    {
      'workspaceId': workspaceId,
      'observationId': observationId,
    },
  );

  _ida.Future<List<_i8fnj3lu.PackageObservation>> list(int workspaceId) =>
      caller.callServerEndpoint<List<_i8fnj3lu.PackageObservation>>(
        'package',
        'list',
        {'workspaceId': workspaceId},
      );

  /// Live changes for members. Membership is checked on subscribe and again
  /// before every event; a removed member receives `revoked` and the stream
  /// ends.
  _ida.Stream<_ig3g16ho.WorkspaceEvent> watch(int workspaceId) =>
      caller.callStreamingServerEndpoint<
        _ida.Stream<_ig3g16ho.WorkspaceEvent>,
        _ig3g16ho.WorkspaceEvent
      >(
        'package',
        'watch',
        {'workspaceId': workspaceId},
        {},
      );
}

/// {@category Endpoint}
class EndpointProviderConnection extends _isc.EndpointRef {
  EndpointProviderConnection(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'providerConnection';

  _ida.Future<_in1j36wn.ProviderConnections> status() =>
      caller.callServerEndpoint<_in1j36wn.ProviderConnections>(
        'providerConnection',
        'status',
        {},
      );

  _ida.Future<_in1j36wn.ProviderConnections> save(
    String provider,
    String key,
  ) => caller.callServerEndpoint<_in1j36wn.ProviderConnections>(
    'providerConnection',
    'save',
    {
      'provider': provider,
      'key': key,
    },
  );

  _ida.Future<_in1j36wn.ProviderConnections> remove(String provider) =>
      caller.callServerEndpoint<_in1j36wn.ProviderConnections>(
        'providerConnection',
        'remove',
        {'provider': provider},
      );

  _ida.Future<_in1j36wn.ProviderConnections> select(String provider) =>
      caller.callServerEndpoint<_in1j36wn.ProviderConnections>(
        'providerConnection',
        'select',
        {'provider': provider},
      );
}

/// {@category Endpoint}
class EndpointReconstruction extends _isc.EndpointRef {
  EndpointReconstruction(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'reconstruction';

  _ida.Future<_i98h0ksx.ReconstructionJob?> latest(String sessionKey) =>
      caller.callServerEndpoint<_i98h0ksx.ReconstructionJob?>(
        'reconstruction',
        'latest',
        {'sessionKey': sessionKey},
      );

  _ida.Future<_i98h0ksx.ReconstructionJob> start(
    String sessionKey,
    String requestId,
    _idt.ByteData image,
  ) => caller.callServerEndpoint<_i98h0ksx.ReconstructionJob>(
    'reconstruction',
    'start',
    {
      'sessionKey': sessionKey,
      'requestId': requestId,
      'image': image,
    },
  );

  _ida.Future<_i98h0ksx.ReconstructionJob> status(int jobId) =>
      caller.callServerEndpoint<_i98h0ksx.ReconstructionJob>(
        'reconstruction',
        'status',
        {'jobId': jobId},
      );

  _ida.Future<_idt.ByteData> model(int jobId) =>
      caller.callServerEndpoint<_idt.ByteData>(
        'reconstruction',
        'model',
        {'jobId': jobId},
      );
}

/// Resolves scanned codes against AXIOM's registry and keeps each scan as an
/// observation owned by the account that sent it.
///
/// The server re-reads every payload itself; nothing the app decided about a
/// code is trusted. Each request carries an ID the app generated for that
/// physical scan, so a retry after a dropped connection returns the stored
/// result instead of recording the scan twice.
/// {@category Endpoint}
class EndpointScan extends _isc.EndpointRef {
  EndpointScan(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'scan';

  _ida.Future<_i8e486nk.ScanResolution> resolveScan(
    String requestId,
    String rawPayload,
    String format,
    DateTime scannedAt,
  ) => caller.callServerEndpoint<_i8e486nk.ScanResolution>(
    'scan',
    'resolveScan',
    {
      'requestId': requestId,
      'rawPayload': rawPayload,
      'format': format,
      'scannedAt': scannedAt,
    },
  );

  /// Marks an observation as confirmed by the user. Only ever called from an
  /// explicit user action in the app; codes that failed validation cannot be
  /// confirmed.
  _ida.Future<_i8e486nk.ScanResolution> confirmObservation(int observationId) =>
      caller.callServerEndpoint<_i8e486nk.ScanResolution>(
        'scan',
        'confirmObservation',
        {'observationId': observationId},
      );
}

/// Creating a workspace, inviting a second account by a code the owner
/// hands over in person, and joining. Nothing is ever sent automatically.
/// {@category Endpoint}
class EndpointWorkspaces extends _isc.EndpointRef {
  EndpointWorkspaces(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'workspaces';

  _ida.Future<_idmr1u5f.WorkspaceSummary> create(String name) =>
      caller.callServerEndpoint<_idmr1u5f.WorkspaceSummary>(
        'workspaces',
        'create',
        {'name': name},
      );

  _ida.Future<List<_idmr1u5f.WorkspaceSummary>> mine() =>
      caller.callServerEndpoint<List<_idmr1u5f.WorkspaceSummary>>(
        'workspaces',
        'mine',
        {},
      );

  /// A single-use code, valid for 48 hours. Owner only. The code is shown
  /// once; only its hash is stored.
  _ida.Future<_i63ycyz3.WorkspaceInviteCode> createInvite(int workspaceId) =>
      caller.callServerEndpoint<_i63ycyz3.WorkspaceInviteCode>(
        'workspaces',
        'createInvite',
        {'workspaceId': workspaceId},
      );

  _ida.Future<_idmr1u5f.WorkspaceSummary> join(String code) =>
      caller.callServerEndpoint<_idmr1u5f.WorkspaceSummary>(
        'workspaces',
        'join',
        {'code': code},
      );

  /// Owner removes a member, or a member leaves. Open streams of the
  /// removed account end with a `revoked` event.
  _ida.Future<void> removeMember(
    int workspaceId,
    String userId,
  ) => caller.callServerEndpoint<void>(
    'workspaces',
    'removeMember',
    {
      'workspaceId': workspaceId,
      'userId': userId,
    },
  );
}

/// This is an example endpoint that returns a greeting message through
/// its [hello] method.
/// {@category Endpoint}
class EndpointGreeting extends _isc.EndpointRef {
  EndpointGreeting(_isc.EndpointCaller caller) : super(caller);

  @override
  String get name => 'greeting';

  /// Returns a personalized greeting message: "Hello {name}".
  _ida.Future<_i0pqr1hi.Greeting> hello(String name) =>
      caller.callServerEndpoint<_i0pqr1hi.Greeting>(
        'greeting',
        'hello',
        {'name': name},
      );
}

class Modules {
  Modules(Client client) : _client = client;

  final Client _client;

  late final _iaic.Caller serverpod_auth_idp = _iaic.Caller(_client);

  late final _iacc.Caller serverpod_auth_core = _iacc.Caller(_client);
}

class Client extends _isc.ServerpodClientShared {
  Client(
    String host, {
    dynamic securityContext,
    Duration? streamingConnectionTimeout,
    Duration? connectionTimeout,
    Function(
      _isc.MethodCallContext,
      Object,
      StackTrace,
    )?
    onFailedCall,
    Function(_isc.MethodCallContext)? onSucceededCall,
    bool? disconnectStreamsOnLostInternetConnection,
    _i85jenna.Client? httpClientOverride,
  }) : super(
         host,
         _il2as5qe.Protocol(),
         securityContext: securityContext,
         streamingConnectionTimeout: streamingConnectionTimeout,
         connectionTimeout: connectionTimeout,
         onFailedCall: onFailedCall,
         onSucceededCall: onSucceededCall,
         disconnectStreamsOnLostInternetConnection:
             disconnectStreamsOnLostInternetConnection,
         httpClientOverride: httpClientOverride,
       );

  late final EndpointEmailIdp emailIdp = EndpointEmailIdp(this);

  late final EndpointJwtRefresh jwtRefresh = EndpointJwtRefresh(this);

  late final EndpointAccess access = EndpointAccess(this);

  late final EndpointAssist assist = EndpointAssist(this);

  late final EndpointReferenceCatalog referenceCatalog =
      EndpointReferenceCatalog(this);

  late final EndpointInspection inspection = EndpointInspection(this);

  late final EndpointLots lots = EndpointLots(this);

  late final EndpointMotion motion = EndpointMotion(this);

  late final EndpointScoreboard scoreboard = EndpointScoreboard(this);

  late final EndpointPackage package = EndpointPackage(this);

  late final EndpointProviderConnection providerConnection =
      EndpointProviderConnection(this);

  late final EndpointReconstruction reconstruction = EndpointReconstruction(
    this,
  );

  late final EndpointScan scan = EndpointScan(this);

  late final EndpointWorkspaces workspaces = EndpointWorkspaces(this);

  late final EndpointGreeting greeting = EndpointGreeting(this);

  late final Modules modules = Modules(this);

  @override
  Map<String, _isc.EndpointRef> get endpointRefLookup => {
    'emailIdp': emailIdp,
    'jwtRefresh': jwtRefresh,
    'access': access,
    'assist': assist,
    'referenceCatalog': referenceCatalog,
    'inspection': inspection,
    'lots': lots,
    'motion': motion,
    'scoreboard': scoreboard,
    'package': package,
    'providerConnection': providerConnection,
    'reconstruction': reconstruction,
    'scan': scan,
    'workspaces': workspaces,
    'greeting': greeting,
  };

  @override
  Map<String, _isc.ModuleEndpointCaller> get moduleLookup => {
    'serverpod_auth_idp': modules.serverpod_auth_idp,
    'serverpod_auth_core': modules.serverpod_auth_core,
  };
}
