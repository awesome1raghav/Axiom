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
import 'dart:typed_data' as _idt;
import 'package:axiom_server/src/generated/inspection/inspection_content.dart'
    as _iog6wi9m;
import 'package:serverpod/serverpod.dart' as _is;
import 'package:serverpod_auth_core_server/serverpod_auth_core_server.dart'
    as _iacs;
import 'package:serverpod_auth_idp_server/serverpod_auth_idp_server.dart'
    as _iais;
import '../auth/email_idp_endpoint.dart' as _iuc1hd5t;
import '../auth/jwt_refresh_endpoint.dart' as _inwq3ztq;
import '../endpoints/access_endpoint.dart' as _ihssvuzb;
import '../endpoints/assist_endpoint.dart' as _ipxuy2wf;
import '../endpoints/inspection_endpoint.dart' as _iezvkxu9;
import '../endpoints/lots_endpoint.dart' as _i3sln5y5;
import '../endpoints/motion_endpoint.dart' as _ingqaunp;
import '../endpoints/package_endpoint.dart' as _i09orams;
import '../endpoints/provider_connection_endpoint.dart' as _i4dab0g1;
import '../endpoints/reconstruction_endpoint.dart' as _isdtdsar;
import '../endpoints/scan_endpoint.dart' as _i5jlder5;
import '../endpoints/workspaces_endpoint.dart' as _imss87eg;
import '../greetings/greeting_endpoint.dart' as _il624ik7;

class Endpoints extends _is.EndpointDispatch {
  @override
  void initializeEndpoints(_is.Server server) {
    initializeOwnEndpoints(server);
    modules['serverpod_auth_idp'] = _iais.Endpoints()
      ..initializeOwnEndpoints(server);
    modules['serverpod_auth_core'] = _iacs.Endpoints()
      ..initializeOwnEndpoints(server);
  }

  @override
  void initializeOwnEndpoints(_is.Server server) {
    var endpoints = <String, _is.Endpoint>{
      'emailIdp': _iuc1hd5t.EmailIdpEndpoint()
        ..initialize(
          server,
          'emailIdp',
          null,
        ),
      'jwtRefresh': _inwq3ztq.JwtRefreshEndpoint()
        ..initialize(
          server,
          'jwtRefresh',
          null,
        ),
      'access': _ihssvuzb.AccessEndpoint()
        ..initialize(
          server,
          'access',
          null,
        ),
      'assist': _ipxuy2wf.AssistEndpoint()
        ..initialize(
          server,
          'assist',
          null,
        ),
      'referenceCatalog': _iezvkxu9.ReferenceCatalogEndpoint()
        ..initialize(
          server,
          'referenceCatalog',
          null,
        ),
      'inspection': _iezvkxu9.InspectionEndpoint()
        ..initialize(
          server,
          'inspection',
          null,
        ),
      'lots': _i3sln5y5.LotsEndpoint()
        ..initialize(
          server,
          'lots',
          null,
        ),
      'motion': _ingqaunp.MotionEndpoint()
        ..initialize(
          server,
          'motion',
          null,
        ),
      'scoreboard': _ingqaunp.ScoreboardEndpoint()
        ..initialize(
          server,
          'scoreboard',
          null,
        ),
      'package': _i09orams.PackageEndpoint()
        ..initialize(
          server,
          'package',
          null,
        ),
      'providerConnection': _i4dab0g1.ProviderConnectionEndpoint()
        ..initialize(
          server,
          'providerConnection',
          null,
        ),
      'reconstruction': _isdtdsar.ReconstructionEndpoint()
        ..initialize(
          server,
          'reconstruction',
          null,
        ),
      'scan': _i5jlder5.ScanEndpoint()
        ..initialize(
          server,
          'scan',
          null,
        ),
      'workspaces': _imss87eg.WorkspacesEndpoint()
        ..initialize(
          server,
          'workspaces',
          null,
        ),
      'greeting': _il624ik7.GreetingEndpoint()
        ..initialize(
          server,
          'greeting',
          null,
        ),
    };
    connectors['emailIdp'] = _is.EndpointConnector(
      name: 'emailIdp',
      endpoint: endpoints['emailIdp']!,
      methodConnectors: {
        'startOtpLogin': _is.MethodConnector(
          name: 'startOtpLogin',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .startOtpLogin(
                    session,
                    email: params['email'],
                  ),
        ),
        'verifyOtpLoginCode': _is.MethodConnector(
          name: 'verifyOtpLoginCode',
          params: {
            'otpLoginRequestId': _is.ParameterDescription(
              name: 'otpLoginRequestId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _is.ParameterDescription(
              name: 'verificationCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .verifyOtpLoginCode(
                    session,
                    otpLoginRequestId: params['otpLoginRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'finishOtpLogin': _is.MethodConnector(
          name: 'finishOtpLogin',
          params: {
            'otpLoginToken': _is.ParameterDescription(
              name: 'otpLoginToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishOtpLogin(
                    session,
                    otpLoginToken: params['otpLoginToken'],
                  ),
        ),
        'finishOtpRegistration': _is.MethodConnector(
          name: 'finishOtpRegistration',
          params: {
            'otpLoginToken': _is.ParameterDescription(
              name: 'otpLoginToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'password': _is.ParameterDescription(
              name: 'password',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishOtpRegistration(
                    session,
                    otpLoginToken: params['otpLoginToken'],
                    password: params['password'],
                  ),
        ),
        'login': _is.MethodConnector(
          name: 'login',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'password': _is.ParameterDescription(
              name: 'password',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint).login(
                    session,
                    email: params['email'],
                    password: params['password'],
                  ),
        ),
        'startRegistration': _is.MethodConnector(
          name: 'startRegistration',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .startRegistration(
                    session,
                    email: params['email'],
                  ),
        ),
        'verifyRegistrationCode': _is.MethodConnector(
          name: 'verifyRegistrationCode',
          params: {
            'accountRequestId': _is.ParameterDescription(
              name: 'accountRequestId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _is.ParameterDescription(
              name: 'verificationCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .verifyRegistrationCode(
                    session,
                    accountRequestId: params['accountRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'finishRegistration': _is.MethodConnector(
          name: 'finishRegistration',
          params: {
            'registrationToken': _is.ParameterDescription(
              name: 'registrationToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'password': _is.ParameterDescription(
              name: 'password',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishRegistration(
                    session,
                    registrationToken: params['registrationToken'],
                    password: params['password'],
                  ),
        ),
        'startPasswordReset': _is.MethodConnector(
          name: 'startPasswordReset',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .startPasswordReset(
                    session,
                    email: params['email'],
                  ),
        ),
        'verifyPasswordResetCode': _is.MethodConnector(
          name: 'verifyPasswordResetCode',
          params: {
            'passwordResetRequestId': _is.ParameterDescription(
              name: 'passwordResetRequestId',
              type: _is.getType<_is.UuidValue>(),
              nullable: false,
            ),
            'verificationCode': _is.ParameterDescription(
              name: 'verificationCode',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .verifyPasswordResetCode(
                    session,
                    passwordResetRequestId: params['passwordResetRequestId'],
                    verificationCode: params['verificationCode'],
                  ),
        ),
        'finishPasswordReset': _is.MethodConnector(
          name: 'finishPasswordReset',
          params: {
            'finishPasswordResetToken': _is.ParameterDescription(
              name: 'finishPasswordResetToken',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'newPassword': _is.ParameterDescription(
              name: 'newPassword',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .finishPasswordReset(
                    session,
                    finishPasswordResetToken:
                        params['finishPasswordResetToken'],
                    newPassword: params['newPassword'],
                  ),
        ),
        'hasAccount': _is.MethodConnector(
          name: 'hasAccount',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['emailIdp'] as _iuc1hd5t.EmailIdpEndpoint)
                  .hasAccount(session),
        ),
      },
    );
    connectors['jwtRefresh'] = _is.EndpointConnector(
      name: 'jwtRefresh',
      endpoint: endpoints['jwtRefresh']!,
      methodConnectors: {
        'refreshAccessToken': _is.MethodConnector(
          name: 'refreshAccessToken',
          params: {
            'refreshToken': _is.ParameterDescription(
              name: 'refreshToken',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['jwtRefresh'] as _inwq3ztq.JwtRefreshEndpoint)
                      .refreshAccessToken(
                        session,
                        refreshToken: params['refreshToken'],
                      ),
        ),
      },
    );
    connectors['access'] = _is.EndpointConnector(
      name: 'access',
      endpoint: endpoints['access']!,
      methodConnectors: {
        'status': _is.MethodConnector(
          name: 'status',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['access'] as _ihssvuzb.AccessEndpoint)
                  .status(session),
        ),
        'request': _is.MethodConnector(
          name: 'request',
          params: {
            'email': _is.ParameterDescription(
              name: 'email',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['access'] as _ihssvuzb.AccessEndpoint).request(
                    session,
                    params['email'],
                  ),
        ),
      },
    );
    connectors['assist'] = _is.EndpointConnector(
      name: 'assist',
      endpoint: endpoints['assist']!,
      methodConnectors: {
        'check': _is.MethodConnector(
          name: 'check',
          params: {
            'provider': _is.ParameterDescription(
              name: 'provider',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'key': _is.ParameterDescription(
              name: 'key',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['assist'] as _ipxuy2wf.AssistEndpoint).check(
                    session,
                    params['provider'],
                    params['key'],
                  ),
        ),
        'answer': _is.MethodConnector(
          name: 'answer',
          params: {
            'provider': _is.ParameterDescription(
              name: 'provider',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'key': _is.ParameterDescription(
              name: 'key',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'context': _is.ParameterDescription(
              name: 'context',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'question': _is.ParameterDescription(
              name: 'question',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['assist'] as _ipxuy2wf.AssistEndpoint).answer(
                    session,
                    params['provider'],
                    params['key'],
                    params['context'],
                    params['question'],
                  ),
        ),
        'answerAboutPhoto': _is.MethodConnector(
          name: 'answerAboutPhoto',
          params: {
            'provider': _is.ParameterDescription(
              name: 'provider',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'key': _is.ParameterDescription(
              name: 'key',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'context': _is.ParameterDescription(
              name: 'context',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'question': _is.ParameterDescription(
              name: 'question',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'image': _is.ParameterDescription(
              name: 'image',
              type: _is.getType<_idt.ByteData>(),
              nullable: false,
            ),
            'mimeType': _is.ParameterDescription(
              name: 'mimeType',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['assist'] as _ipxuy2wf.AssistEndpoint)
                  .answerAboutPhoto(
                    session,
                    params['provider'],
                    params['key'],
                    params['context'],
                    params['question'],
                    params['image'],
                    params['mimeType'],
                  ),
        ),
        'liveToken': _is.MethodConnector(
          name: 'liveToken',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['assist'] as _ipxuy2wf.AssistEndpoint)
                  .liveToken(session),
        ),
        'searchPhoto': _is.MethodConnector(
          name: 'searchPhoto',
          params: {
            'key': _is.ParameterDescription(
              name: 'key',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'photo': _is.ParameterDescription(
              name: 'photo',
              type: _is.getType<_idt.ByteData>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['assist'] as _ipxuy2wf.AssistEndpoint).searchPhoto(
                    session,
                    params['key'],
                    params['photo'],
                  ),
        ),
      },
    );
    connectors['referenceCatalog'] = _is.EndpointConnector(
      name: 'referenceCatalog',
      endpoint: endpoints['referenceCatalog']!,
      methodConnectors: {
        'read': _is.MethodConnector(
          name: 'read',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['referenceCatalog']
                          as _iezvkxu9.ReferenceCatalogEndpoint)
                      .read(session),
        ),
      },
    );
    connectors['inspection'] = _is.EndpointConnector(
      name: 'inspection',
      endpoint: endpoints['inspection']!,
      methodConnectors: {
        'list': _is.MethodConnector(
          name: 'list',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['inspection'] as _iezvkxu9.InspectionEndpoint)
                      .list(session),
        ),
        'read': _is.MethodConnector(
          name: 'read',
          params: {
            'sessionKey': _is.ParameterDescription(
              name: 'sessionKey',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['inspection'] as _iezvkxu9.InspectionEndpoint)
                      .read(
                        session,
                        params['sessionKey'],
                      ),
        ),
        'create': _is.MethodConnector(
          name: 'create',
          params: {
            'content': _is.ParameterDescription(
              name: 'content',
              type: _is.getType<_iog6wi9m.InspectionContent>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['inspection'] as _iezvkxu9.InspectionEndpoint)
                      .create(
                        session,
                        params['content'],
                      ),
        ),
        'save': _is.MethodConnector(
          name: 'save',
          params: {
            'sessionKey': _is.ParameterDescription(
              name: 'sessionKey',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'expectedVersion': _is.ParameterDescription(
              name: 'expectedVersion',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'content': _is.ParameterDescription(
              name: 'content',
              type: _is.getType<_iog6wi9m.InspectionContent>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['inspection'] as _iezvkxu9.InspectionEndpoint)
                      .save(
                        session,
                        params['sessionKey'],
                        params['expectedVersion'],
                        params['content'],
                      ),
        ),
        'delete': _is.MethodConnector(
          name: 'delete',
          params: {
            'sessionKey': _is.ParameterDescription(
              name: 'sessionKey',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['inspection'] as _iezvkxu9.InspectionEndpoint)
                      .delete(
                        session,
                        params['sessionKey'],
                      ),
        ),
        'referenceAnswer': _is.MethodConnector(
          name: 'referenceAnswer',
          params: {
            'sessionKey': _is.ParameterDescription(
              name: 'sessionKey',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'question': _is.ParameterDescription(
              name: 'question',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'componentId': _is.ParameterDescription(
              name: 'componentId',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['inspection'] as _iezvkxu9.InspectionEndpoint)
                      .referenceAnswer(
                        session,
                        params['sessionKey'],
                        params['question'],
                        params['componentId'],
                      ),
        ),
      },
    );
    connectors['lots'] = _is.EndpointConnector(
      name: 'lots',
      endpoint: endpoints['lots']!,
      methodConnectors: {
        'expiryOrder': _is.MethodConnector(
          name: 'expiryOrder',
          params: {
            'gtin': _is.ParameterDescription(
              name: 'gtin',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['lots'] as _i3sln5y5.LotsEndpoint).expiryOrder(
                    session,
                    params['gtin'],
                  ),
        ),
      },
    );
    connectors['motion'] = _is.EndpointConnector(
      name: 'motion',
      endpoint: endpoints['motion']!,
      methodConnectors: {
        'start': _is.MethodConnector(
          name: 'start',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['motion'] as _ingqaunp.MotionEndpoint)
                  .start(session),
        ),
        'finish': _is.MethodConnector(
          name: 'finish',
          params: {
            'runId': _is.ParameterDescription(
              name: 'runId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'samples': _is.ParameterDescription(
              name: 'samples',
              type: _is.getType<List<int>>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['motion'] as _ingqaunp.MotionEndpoint).finish(
                    session,
                    params['runId'],
                    params['samples'],
                  ),
        ),
      },
    );
    connectors['scoreboard'] = _is.EndpointConnector(
      name: 'scoreboard',
      endpoint: endpoints['scoreboard']!,
      methodConnectors: {
        'top': _is.MethodConnector(
          name: 'top',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['scoreboard'] as _ingqaunp.ScoreboardEndpoint).top(
                    session,
                  ),
        ),
      },
    );
    connectors['package'] = _is.EndpointConnector(
      name: 'package',
      endpoint: endpoints['package']!,
      methodConnectors: {
        'submitDateObservation': _is.MethodConnector(
          name: 'submitDateObservation',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'packageId': _is.ParameterDescription(
              name: 'packageId',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'capturedAt': _is.ParameterDescription(
              name: 'capturedAt',
              type: _is.getType<DateTime>(),
              nullable: false,
            ),
            'rawBarcode': _is.ParameterDescription(
              name: 'rawBarcode',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'barcodeFormat': _is.ParameterDescription(
              name: 'barcodeFormat',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'printedText': _is.ParameterDescription(
              name: 'printedText',
              type: _is.getType<String?>(),
              nullable: true,
            ),
            'sourceType': _is.ParameterDescription(
              name: 'sourceType',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'ocrEngine': _is.ParameterDescription(
              name: 'ocrEngine',
              type: _is.getType<String?>(),
              nullable: true,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['package'] as _i09orams.PackageEndpoint)
                  .submitDateObservation(
                    session,
                    params['workspaceId'],
                    params['packageId'],
                    params['capturedAt'],
                    params['rawBarcode'],
                    params['barcodeFormat'],
                    params['printedText'],
                    params['sourceType'],
                    params['ocrEngine'],
                  ),
        ),
        'reviewDateObservation': _is.MethodConnector(
          name: 'reviewDateObservation',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'observationId': _is.ParameterDescription(
              name: 'observationId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'expectedVersion': _is.ParameterDescription(
              name: 'expectedVersion',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'dateKind': _is.ParameterDescription(
              name: 'dateKind',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'date': _is.ParameterDescription(
              name: 'date',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'precision': _is.ParameterDescription(
              name: 'precision',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['package'] as _i09orams.PackageEndpoint)
                  .reviewDateObservation(
                    session,
                    params['workspaceId'],
                    params['observationId'],
                    params['expectedVersion'],
                    params['dateKind'],
                    params['date'],
                    params['precision'],
                  ),
        ),
        'uploadCrop': _is.MethodConnector(
          name: 'uploadCrop',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'observationId': _is.ParameterDescription(
              name: 'observationId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'image': _is.ParameterDescription(
              name: 'image',
              type: _is.getType<_idt.ByteData>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['package'] as _i09orams.PackageEndpoint)
                  .uploadCrop(
                    session,
                    params['workspaceId'],
                    params['observationId'],
                    params['image'],
                  ),
        ),
        'readCrop': _is.MethodConnector(
          name: 'readCrop',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'observationId': _is.ParameterDescription(
              name: 'observationId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['package'] as _i09orams.PackageEndpoint).readCrop(
                    session,
                    params['workspaceId'],
                    params['observationId'],
                  ),
        ),
        'list': _is.MethodConnector(
          name: 'list',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['package'] as _i09orams.PackageEndpoint).list(
                    session,
                    params['workspaceId'],
                  ),
        ),
        'watch': _is.MethodStreamConnector(
          name: 'watch',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          streamParams: {},
          returnType: _is.MethodStreamReturnType.streamType,
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
                Map<String, Stream> streamParams,
              ) => (endpoints['package'] as _i09orams.PackageEndpoint).watch(
                session,
                params['workspaceId'],
              ),
        ),
      },
    );
    connectors['providerConnection'] = _is.EndpointConnector(
      name: 'providerConnection',
      endpoint: endpoints['providerConnection']!,
      methodConnectors: {
        'status': _is.MethodConnector(
          name: 'status',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['providerConnection']
                          as _i4dab0g1.ProviderConnectionEndpoint)
                      .status(session),
        ),
        'save': _is.MethodConnector(
          name: 'save',
          params: {
            'provider': _is.ParameterDescription(
              name: 'provider',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'key': _is.ParameterDescription(
              name: 'key',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['providerConnection']
                          as _i4dab0g1.ProviderConnectionEndpoint)
                      .save(
                        session,
                        params['provider'],
                        params['key'],
                      ),
        ),
        'remove': _is.MethodConnector(
          name: 'remove',
          params: {
            'provider': _is.ParameterDescription(
              name: 'provider',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['providerConnection']
                          as _i4dab0g1.ProviderConnectionEndpoint)
                      .remove(
                        session,
                        params['provider'],
                      ),
        ),
        'select': _is.MethodConnector(
          name: 'select',
          params: {
            'provider': _is.ParameterDescription(
              name: 'provider',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['providerConnection']
                          as _i4dab0g1.ProviderConnectionEndpoint)
                      .select(
                        session,
                        params['provider'],
                      ),
        ),
      },
    );
    connectors['reconstruction'] = _is.EndpointConnector(
      name: 'reconstruction',
      endpoint: endpoints['reconstruction']!,
      methodConnectors: {
        'latest': _is.MethodConnector(
          name: 'latest',
          params: {
            'sessionKey': _is.ParameterDescription(
              name: 'sessionKey',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['reconstruction']
                          as _isdtdsar.ReconstructionEndpoint)
                      .latest(
                        session,
                        params['sessionKey'],
                      ),
        ),
        'start': _is.MethodConnector(
          name: 'start',
          params: {
            'sessionKey': _is.ParameterDescription(
              name: 'sessionKey',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'requestId': _is.ParameterDescription(
              name: 'requestId',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'image': _is.ParameterDescription(
              name: 'image',
              type: _is.getType<_idt.ByteData>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['reconstruction']
                          as _isdtdsar.ReconstructionEndpoint)
                      .start(
                        session,
                        params['sessionKey'],
                        params['requestId'],
                        params['image'],
                      ),
        ),
        'status': _is.MethodConnector(
          name: 'status',
          params: {
            'jobId': _is.ParameterDescription(
              name: 'jobId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['reconstruction']
                          as _isdtdsar.ReconstructionEndpoint)
                      .status(
                        session,
                        params['jobId'],
                      ),
        ),
        'model': _is.MethodConnector(
          name: 'model',
          params: {
            'jobId': _is.ParameterDescription(
              name: 'jobId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['reconstruction']
                          as _isdtdsar.ReconstructionEndpoint)
                      .model(
                        session,
                        params['jobId'],
                      ),
        ),
      },
    );
    connectors['scan'] = _is.EndpointConnector(
      name: 'scan',
      endpoint: endpoints['scan']!,
      methodConnectors: {
        'resolveScan': _is.MethodConnector(
          name: 'resolveScan',
          params: {
            'requestId': _is.ParameterDescription(
              name: 'requestId',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'rawPayload': _is.ParameterDescription(
              name: 'rawPayload',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'format': _is.ParameterDescription(
              name: 'format',
              type: _is.getType<String>(),
              nullable: false,
            ),
            'scannedAt': _is.ParameterDescription(
              name: 'scannedAt',
              type: _is.getType<DateTime>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['scan'] as _i5jlder5.ScanEndpoint).resolveScan(
                    session,
                    params['requestId'],
                    params['rawPayload'],
                    params['format'],
                    params['scannedAt'],
                  ),
        ),
        'confirmObservation': _is.MethodConnector(
          name: 'confirmObservation',
          params: {
            'observationId': _is.ParameterDescription(
              name: 'observationId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async => (endpoints['scan'] as _i5jlder5.ScanEndpoint)
                  .confirmObservation(
                    session,
                    params['observationId'],
                  ),
        ),
      },
    );
    connectors['workspaces'] = _is.EndpointConnector(
      name: 'workspaces',
      endpoint: endpoints['workspaces']!,
      methodConnectors: {
        'create': _is.MethodConnector(
          name: 'create',
          params: {
            'name': _is.ParameterDescription(
              name: 'name',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['workspaces'] as _imss87eg.WorkspacesEndpoint)
                      .create(
                        session,
                        params['name'],
                      ),
        ),
        'mine': _is.MethodConnector(
          name: 'mine',
          params: {},
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['workspaces'] as _imss87eg.WorkspacesEndpoint)
                      .mine(session),
        ),
        'createInvite': _is.MethodConnector(
          name: 'createInvite',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['workspaces'] as _imss87eg.WorkspacesEndpoint)
                      .createInvite(
                        session,
                        params['workspaceId'],
                      ),
        ),
        'join': _is.MethodConnector(
          name: 'join',
          params: {
            'code': _is.ParameterDescription(
              name: 'code',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['workspaces'] as _imss87eg.WorkspacesEndpoint)
                      .join(
                        session,
                        params['code'],
                      ),
        ),
        'removeMember': _is.MethodConnector(
          name: 'removeMember',
          params: {
            'workspaceId': _is.ParameterDescription(
              name: 'workspaceId',
              type: _is.getType<int>(),
              nullable: false,
            ),
            'userId': _is.ParameterDescription(
              name: 'userId',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['workspaces'] as _imss87eg.WorkspacesEndpoint)
                      .removeMember(
                        session,
                        params['workspaceId'],
                        params['userId'],
                      ),
        ),
      },
    );
    connectors['greeting'] = _is.EndpointConnector(
      name: 'greeting',
      endpoint: endpoints['greeting']!,
      methodConnectors: {
        'hello': _is.MethodConnector(
          name: 'hello',
          params: {
            'name': _is.ParameterDescription(
              name: 'name',
              type: _is.getType<String>(),
              nullable: false,
            ),
          },
          call:
              (
                _is.Session session,
                Map<String, dynamic> params,
              ) async =>
                  (endpoints['greeting'] as _il624ik7.GreetingEndpoint).hello(
                    session,
                    params['name'],
                  ),
        ),
      },
    );
  }
}
