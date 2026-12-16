import 'package:dio/dio.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/network/dio_factory.dart';
import '../core/theme/app_theme.dart';
import '../features/welcome/application/locale_cubit.dart';
import '../features/auth/data/session_remote_data_source.dart';
import '../features/auth/data/session_repository_impl.dart';
import '../features/auth/data/third_party_requester_session_repository_impl.dart';
import '../features/auth/domain/session_repository.dart';
import '../features/auth/domain/session_user.dart';
import '../features/auth/domain/third_party_requester_session_repository.dart';
import '../features/auth/data/beneficiary_registration_remote_data_source.dart';
import '../features/auth/data/beneficiary_registration_repository_impl.dart';
import '../features/auth/domain/beneficiary_registration_repository.dart';
import '../features/auth/application/create_account_bloc.dart';
import '../features/auth/application/session_bloc.dart';
import '../features/auth/application/third_party_requester_session_bloc.dart';
import '../features/auth/presentation/create_account_page.dart';
import '../features/auth/presentation/sign_in_page.dart';
import '../features/auth/presentation/session_expired_page.dart';
import '../features/auth/presentation/profile_page.dart';
import '../features/requests/application/requests_bloc.dart';
import '../features/requests/application/request_progress_bloc.dart';
import '../features/requests/data/requests_remote_data_source.dart';
import '../features/requests/data/requests_repository_impl.dart';
import '../features/requests/data/request_progress_remote_data_source.dart';
import '../features/requests/data/request_progress_repository_impl.dart';
import '../features/requests/data/single_need_remote_data_source.dart';
import '../features/requests/data/single_need_submission_repository_impl.dart';
import '../features/requests/domain/requests_repository.dart';
import '../features/requests/domain/request_progress_repository.dart';
import '../features/requests/domain/single_need_submission.dart';
import '../features/requests/application/single_need_submission_bloc.dart';
import '../features/requests/presentation/single_need_request_page.dart';
import '../features/requests/presentation/beneficiary_home_page.dart';
import '../features/requests/presentation/my_requests_page.dart';
import '../features/requests/presentation/request_details_page.dart';
import '../features/requests/application/multi_need_bloc.dart';
import '../features/requests/data/multi_need_remote_data_source.dart';
import '../features/requests/data/multi_need_repository_impl.dart';
import '../features/requests/domain/multi_need_request.dart';
import '../features/requests/presentation/multi_need_request_page.dart';
import '../features/third_party_requester/data/third_party_requester_remote_data_source.dart';
import '../features/third_party_requester/data/third_party_requester_repository_impl.dart';
import '../features/third_party_requester/domain/requester_repository.dart';
import '../features/third_party_requester/application/requester_intake_bloc.dart';
import '../features/third_party_requester/application/requester_workspace_bloc.dart';
import '../features/third_party_requester/presentation/requester_auth_pages.dart';
import '../features/third_party_requester/presentation/requester_home_page.dart';
import '../features/third_party_requester/presentation/requester_intake_page.dart';
import '../features/welcome/presentation/welcome_page.dart';
import '../l10n/generated/app_localizations.dart';
import 'app_routes.dart';

class HelpingHandsApp extends StatelessWidget {
  const HelpingHandsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<CookieJar>(create: (_) => CookieJar()),
        RepositoryProvider<Dio>(
          create: (context) =>
              DioFactory.create(cookieJar: context.read<CookieJar>()),
          dispose: (dio) => dio.close(force: true),
        ),
        RepositoryProvider<SessionRemoteDataSource>(
          create: (context) => SessionRemoteDataSource(
            context.read<Dio>(),
            context.read<CookieJar>(),
          ),
        ),
        RepositoryProvider<SessionRepository>(
          create: (context) =>
              SessionRepositoryImpl(context.read<SessionRemoteDataSource>()),
        ),
        RepositoryProvider<ThirdPartyRequesterSessionRepository>(
          create: (context) => ThirdPartyRequesterSessionRepositoryImpl(
            context.read<SessionRemoteDataSource>(),
          ),
        ),
        RepositoryProvider<ThirdPartyRequesterRepository>(
          create: (context) => ThirdPartyRequesterRepositoryImpl(
            ThirdPartyRequesterRemoteDataSource(context.read<Dio>()),
            context.read<ThirdPartyRequesterSessionRepository>(),
          ),
        ),
        RepositoryProvider<BeneficiaryRegistrationRepository>(
          create: (context) => BeneficiaryRegistrationRepositoryImpl(
            BeneficiaryRegistrationRemoteDataSource(context.read<Dio>()),
          ),
        ),
        RepositoryProvider<RequestsRepository>(
          create: (context) => RequestsRepositoryImpl(
            RequestsRemoteDataSource(context.read<Dio>()),
            context.read<SessionRepository>(),
          ),
        ),
        RepositoryProvider<SingleNeedSubmissionRepository>(
          create: (context) => SingleNeedSubmissionRepositoryImpl(
            SingleNeedRemoteDataSource(context.read<Dio>()),
            context.read<SessionRepository>(),
          ),
        ),
        RepositoryProvider<MultiNeedRepository>(
          create: (context) => MultiNeedRepositoryImpl(
            MultiNeedRemoteDataSource(context.read<Dio>()),
            context.read<SessionRepository>(),
          ),
        ),
        RepositoryProvider<RequestProgressRepository>(
          create: (context) => RequestProgressRepositoryImpl(
            RequestProgressRemoteDataSource(context.read<Dio>()),
            context.read<SessionRepository>(),
          ),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => LocaleCubit()),
          BlocProvider(
            create: (context) => ThirdPartyRequesterSessionBloc(
              context.read<ThirdPartyRequesterSessionRepository>(),
            ),
          ),
        ],
        child: BlocBuilder<LocaleCubit, Locale>(
          builder: (context, locale) => MaterialApp(
            title: 'Helping Hands',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            locale: locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            initialRoute: AppRoutes.welcome,
            routes: {
              AppRoutes.welcome: (_) => const WelcomePage(),
              AppRoutes.createAccount: (context) => BlocProvider(
                create: (context) => CreateAccountBloc(
                  context.read<BeneficiaryRegistrationRepository>(),
                ),
                child: const CreateAccountPage(),
              ),
              AppRoutes.signIn: (context) => BlocProvider(
                create: (context) =>
                    SessionBloc(context.read<SessionRepository>()),
                child: _signInPage(context),
              ),
              AppRoutes.sessionExpired: (_) => const SessionExpiredPage(),
              AppRoutes.profile: (context) {
                final initialUser =
                    ModalRoute.of(context)?.settings.arguments as SessionUser?;
                return BlocProvider(
                  create: (context) => SessionBloc(
                    context.read<SessionRepository>(),
                    initialUser: initialUser,
                  ),
                  child: const ProfilePage(),
                );
              },
              AppRoutes.home: (context) =>
                  _requestsPage(context, _homePage(context)),
              AppRoutes.requests: (context) => _requestsPage(
                context,
                MyRequestsPage(
                  user:
                      ModalRoute.of(context)!.settings.arguments as SessionUser,
                ),
              ),
              AppRoutes.singleNeed: (context) {
                final arguments = _homeArguments(context);
                return BlocProvider(
                  create: (context) => SingleNeedSubmissionBloc(
                    context.read<SingleNeedSubmissionRepository>(),
                  ),
                  child: SingleNeedRequestPage(
                    user: arguments.user,
                    profileHint: arguments.profileHint,
                  ),
                );
              },
              AppRoutes.multiNeed: (context) {
                final arguments = _homeArguments(context);
                return BlocProvider(
                  create: (context) =>
                      MultiNeedBloc(context.read<MultiNeedRepository>()),
                  child: MultiNeedRequestPage(
                    user: arguments.user,
                    profileHint: arguments.profileHint,
                  ),
                );
              },
              AppRoutes.requestDetails: (context) {
                final arguments =
                    ModalRoute.of(context)!.settings.arguments
                        as RequestProgressRouteArguments;
                return BlocProvider(
                  create: (context) => RequestProgressBloc(
                    context.read<RequestProgressRepository>(),
                  )..add(RequestProgressRequested(arguments.requestId)),
                  child: RequestDetailsPage(
                    user: arguments.user,
                    requestId: arguments.requestId,
                  ),
                );
              },
              AppRoutes.requesterRegister: (_) =>
                  const RequesterRegistrationPage(),
              AppRoutes.requesterSignIn: (context) => RequesterSignInPage(
                initialEmail:
                    ModalRoute.of(context)?.settings.arguments as String?,
              ),
              AppRoutes.requesterHome: (context) => BlocProvider(
                create: (context) => RequesterWorkspaceBloc(
                  context.read<ThirdPartyRequesterRepository>(),
                )..add(const RequesterRequestsOpened()),
                child: const RequesterHomePage(),
              ),
              AppRoutes.requesterIntake: (context) => BlocProvider(
                create: (context) => RequesterIntakeBloc(
                  context.read<ThirdPartyRequesterRepository>(),
                ),
                child: const RequesterIntakePage(),
              ),
              AppRoutes.requesterProgress: (context) {
                final requestId =
                    ModalRoute.of(context)!.settings.arguments as String;
                return BlocProvider(
                  create: (context) => RequesterWorkspaceBloc(
                    context.read<ThirdPartyRequesterRepository>(),
                  )..add(RequesterProgressOpened(requestId)),
                  child: RequesterProgressPage(requestId: requestId),
                );
              },
            },
          ),
        ),
      ),
    );
  }

  Widget _requestsPage(BuildContext context, Widget child) => BlocProvider(
    create: (context) =>
        RequestsBloc(context.read<RequestsRepository>())
          ..add(const RequestsLoadRequested()),
    child: child,
  );

  Widget _signInPage(BuildContext context) {
    final argument = ModalRoute.of(context)?.settings.arguments;
    final parameters = argument is SignInRouteArguments
        ? argument
        : SignInRouteArguments(email: argument as String?);
    return SignInPage(
      initialEmail: parameters.email,
      profileHint: parameters.profileHint,
    );
  }

  BeneficiaryHomePage _homePage(BuildContext context) {
    final arguments = _homeArguments(context);
    return BeneficiaryHomePage(
      user: arguments.user,
      profileHint: arguments.profileHint,
    );
  }

  BeneficiaryHomeRouteArguments _homeArguments(BuildContext context) {
    final argument = ModalRoute.of(context)!.settings.arguments;
    return argument is BeneficiaryHomeRouteArguments
        ? argument
        : BeneficiaryHomeRouteArguments(argument as SessionUser);
  }
}
