import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/controller/transfer_provider/transfer_provider.dart';
import 'package:maxplug/router/route_constants.dart';
import 'package:maxplug/screen/auth/authscannerpage.dart';
import 'package:maxplug/screen/auth/forgotten_password.dart';
import 'package:maxplug/screen/auth/login_screen.dart';
import 'package:maxplug/screen/auth/main_app_wrapper.dart';
import 'package:maxplug/screen/auth/otp_verification_screen.dart';
import 'package:maxplug/screen/auth/register_screen.dart';
import 'package:maxplug/screen/auth/register_screen2.dart';
import 'package:maxplug/screen/card/card_creation.dart';
import 'package:maxplug/screen/dashboard/more_screen.dart';
import 'package:maxplug/screen/dashboard/transaction_screen.dart';
import 'package:maxplug/screen/home_nav/home_navbar.dart';
import 'package:maxplug/screen/loan/loan_screen.dart';
import 'package:maxplug/screen/onboarding/splash_screen.dart';
import 'package:maxplug/screen/onboarding/welcome_screen.dart';
import 'package:maxplug/screen/pos/pos_screen.dart';
import 'package:maxplug/screen/profile/account_deletion_request.dart';
import 'package:maxplug/screen/profile/card_related_issues.dart';
import 'package:maxplug/screen/profile/change_password_screen.dart';
import 'package:maxplug/screen/profile/change_pin_screen.dart';
import 'package:maxplug/screen/profile/chat_support.dart';
import 'package:maxplug/screen/profile/fix_funding_issue_screen.dart';
import 'package:maxplug/screen/profile/frequently_asked_questions.dart';
import 'package:maxplug/screen/profile/help_and_support_screen.dart';
import 'package:maxplug/screen/profile/kyc_screen.dart';
import 'package:maxplug/screen/profile/selfcare_history.dart';
import 'package:maxplug/screen/profile/support/support_chat_dashboard.dart';
import 'package:maxplug/screen/profile/undelivered_transactions.dart';
import 'package:maxplug/screen/profile/update_account_Details.dart';
import 'package:maxplug/screen/profile/update_personal_info.dart';
import 'package:maxplug/screen/referral/referral_earning_screen.dart';
import 'package:maxplug/screen/services/boost_socials_screen.dart';
import 'package:maxplug/screen/services/buy_airtime_screen.dart';
import 'package:maxplug/screen/services/buy_cable_screen.dart';
import 'package:maxplug/screen/services/buy_data_screen.dart';
import 'package:maxplug/screen/services/buy_electricity_screen.dart';
import 'package:maxplug/screen/services/buy_exam_pin.dart';
import 'package:maxplug/screen/services/buy_giftcard_screen.dart';
import 'package:maxplug/screen/services/e_sim_screen.dart';
import 'package:maxplug/screen/services/flight_screen.dart';
import 'package:maxplug/screen/services/savings_screen.dart';
import 'package:maxplug/screen/services/schedule_order_screen.dart';
import 'package:maxplug/screen/services/send_bulk_sms_screen.dart';
import 'package:maxplug/screen/services/swap_airtime.dart';
import 'package:maxplug/screen/profile/terms_and_screen.dart';
import 'package:maxplug/screen/transfer/fund_account_screen.dart';
import 'package:maxplug/screen/transfer/success_screen.dart';
import 'package:maxplug/screen/transfer/transfer_screen.dart';
import '../main.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: navigatorKey,
    debugLogDiagnostics: true,
    initialLocation: '/',
    routes: [
      // Root route - always match '/'
      // Auth flow routes
      GoRoute(
        path: '/',
        name: splashScreen,
        builder: (context, state) => SplashScreen(),
      ),
      GoRoute(
        path: '/$welcomeScreen',
        name: welcomeScreen,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: '/$loginScreen',
        name: loginScreen,
        builder: (context, state) => LoginScreen(),
      ),
      GoRoute(
        path: '/$registerScreen',
        name: registerScreen,
        builder: (context, state) => RegisterScreen(),
      ),
      GoRoute(
        path: '/$registerScreen2',
        name: registerScreen2,
        builder: (context, state) => RegisterScreen2(),
      ),

      GoRoute(
        path: '/$otpVerificationScreen',
        name: otpVerificationScreen,
        builder: (context, state) => OTPVerificationScreen(),
      ),

      GoRoute(
        path: '/$homeNav',
        name: homeNav,
        builder: (context, state) => HomeNave(),
      ),

      GoRoute(
        path: '/$buyDataScreen',
        name: buyDataScreen,
        builder: (context, state) => BuyDataScreen(),
      ),

      GoRoute(
        path: '/$buyAirtimeScreen',
        name: buyAirtimeScreen,
        builder: (context, state) => BuyAirtimeScreen(),
      ),

      GoRoute(
        path: '/$buyElectricityScreen',
        name: buyElectricityScreen,
        builder: (context, state) => BuyElectricityScreen(),
      ),

      GoRoute(
        path: '/$referralEarningScreen',
        name: referralEarningScreen,
        builder: (context, state) => ReferralEarningScreen(),
      ),

      GoRoute(
        path: '/$buyCableScreen',
        name: buyCableScreen,
        builder: (context, state) => BuyCableTvScreen(),
      ),

      GoRoute(
        path: '/$swapAirtimeScreen',
        name: swapAirtimeScreen,
        builder: (context, state) => SwapAirtimeScreen(),
      ),

      GoRoute(
        path: '/$buyExamPinScreen',
        name: buyExamPinScreen,
        builder: (context, state) => BuyExamPinScreen(),
      ),

      GoRoute(
        path: '/$scheduleOrderScreen',
        name: scheduleOrderScreen,
        builder: (context, state) => ScheduleOrderScreen(),
      ),

      GoRoute(
        path: '/$buyGiftCardScreen',
        name: buyGiftCardScreen,
        builder: (context, state) => GiftCardScreen(),
      ),

      GoRoute(
        path: '/$bulkSmsScreen',
        name: bulkSmsScreen,
        builder: (context, state) => SendBulkSmsScreen(),
      ),

      GoRoute(
        path: '/$moreScreen',
        name: moreScreen,
        builder: (context, state) => MoreScreen(),
      ),
      GoRoute(
        path: '/$flightScreen',
        name: flightScreen,
        builder: (context, state) => FlightBookingScreen(),
      ),

      GoRoute(
        path: '/$savingScreen',
        name: savingScreen,
        builder: (context, state) => SavingsScreen(),
      ),

      GoRoute(
        path: '/$eSimScreen',
        name: eSimScreen,
        builder: (context, state) => ESimScreen(),
      ),

      GoRoute(
        path: '/$createcard',
        name: createcard,
        builder: (context, state) => CardCreationScreen(),
      ),

      GoRoute(
        path: '/$transactionScreen',
        name: transactionScreen,
        builder: (context, state) => TransactionScreen(),
      ),

      GoRoute(
        path: '/$posScreen',
        name: posScreen,
        builder: (context, state) => PosScreen(),
      ),

      GoRoute(
        path: '/$fundWalletScreen',
        name: fundWalletScreen,
        builder: (context, state) => FundWalletScreen(),
      ),

      GoRoute(
        path: '/$boostSocialsScreen',
        name: boostSocialsScreen,
        builder: (context, state) => BoostSocialsScreen(),
      ),

      GoRoute(
        path: '/$termsAndConditonScreen',
        name: termsAndConditonScreen,
        builder: (context, state) => TermsConditionsScreen(),
      ),

      GoRoute(
        path: '/$helpAndSupportScreen',
        name: helpAndSupportScreen,
        builder: (context, state) => HelpAndSupportScreen(),
      ),

      GoRoute(
        path: '/$transferScreen',
        name: transferScreen,
        builder: (context, state) => TransferScreen(),
      ),

      GoRoute(
        path: '/$successScreen',
        name: successScreen,
        builder: (context, state) {
          // final response = state.extra as TransactionResponse;

          return SuccessScreen();
          // return SuccessScreen(response: response);
        },
      ),

      // Add this route
      // GoRoute(
      //   path: '/$authScannerScreen',
      //   name: authScannerScreen,
      //   builder: (context, state) =>  AppLifecycleManager(child: ''),
      // ),
      GoRoute(
        path: '/$kycScreen',
        name: kycScreen,
        builder: (context, state) => KycScreen(),
      ),

      GoRoute(
        path: '/$updatebankdetails',
        name: updatebankdetails,
        builder: (context, state) => UpdateBankAccountScreen(),
      ),

      GoRoute(
        path: '/$UpdatePersonalInfo',
        name: updatePersonalInfo,
        builder: (context, state) => UpdatePersonalInfo(),
      ),

      GoRoute(
        path: '/$changePasswordScreen',
        name: changePasswordScreen,
        builder: (context, state) => ChangePasswordScreen(),
      ),

      GoRoute(
        path: '/$changePinScreen',
        name: changePinScreen,
        builder: (context, state) => ChangePinScreen(),
      ),

      GoRoute(
        path: '/$loanScreen',
        name: loanScreen,
        builder: (context, state) => LoanScreen(),
      ),

      GoRoute(
        path: '/$forgottenPasswordScreen',
        name: forgottenPasswordScreen,
        builder: (context, state) => ForgottenPasswordScreen(),
      ),
      GoRoute(
        path: '/$chatsupport',
        name: chatsupport,
        builder: (context, state) => ChatWithSupportScreen(),
      ),
      GoRoute(
        path: '/$carerelatedissues',
        name: carerelatedissues,
        builder: (context, state) => CardRelatedIssuesScreen(),
      ),
      GoRoute(
        path: '/$fixfunding',
        name: fixfunding,
        builder: (context, state) => FixFundingIssuesScreen(),
      ),
      GoRoute(
        path: '/$faq',
        name: faq,
        builder: (context, state) => FAQScreen(),
      ),
      GoRoute(
        path: '/$selfcare',
        name: selfcare,
        builder: (context, state) => SelfcareHistoryScreen(),
      ),
      GoRoute(
        path: '/$undeliveredtransactions',
        name: undeliveredtransactions,
        builder: (context, state) => UndeliveredTransactionScreen(),
      ),
      GoRoute(
        path: '/$accountdeletion',
        name: accountdeletion,
        builder: (context, state) => AccountDeletionScreen(),
      ),
      GoRoute(
        path: '/$supportchatdashboard',
        name: supportchatdashboard,
        builder: (context, state) => SupportChatListScreen(),
      ),
    ],
    // Add error handler to catch navigation errors
    errorBuilder: (context, state) {
      debugPrint('Navigation error: ${state.error}');
      return const WelcomeScreen(); // Fallback to welcome screen on error
    },
  );
});
