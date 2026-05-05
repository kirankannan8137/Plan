import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:plan_app/controller/app_provider.dart';
import 'package:plan_app/view/home_screen/home_screen.dart';
import 'package:provider/provider.dart';

class OnBoardingScreen extends StatelessWidget {
  const OnBoardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      body: Consumer<AppProvider>(
        builder: (context, value, child) => SafeArea(
          child: Stack(
            children: [
              if (value.onboardScreenIndex == 1)
                Align(
                  alignment: AlignmentDirectional.topStart,
                  child: TextButton(
                    onPressed: () {
                      value.changeOnboardIndex(index: 0);
                    },
                    child: Icon(Icons.arrow_back_ios),
                  ),
                ),
              Align(
                alignment: AlignmentDirectional.topEnd,
                child: TextButton(
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (context) => HomeScreen()),
                      (route) => false,
                    );
                    value.saveOnboardStatus();
                  },
                  child: Text('Skip'),
                ),
              ),
              SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SvgPicture.asset(
                            'assets/plan_onboarding.svg',

                            fit: BoxFit.fill,
                          ),
                          Column(
                            children: [
                              RichText(
                                textAlign: TextAlign.center,
                                text: TextSpan(
                                  children: [
                                    TextSpan(
                                      text: value.onboardScreenIndex == 0
                                          ? 'Stay on'
                                          : 'Plan Your',
                                      style: TextStyle(
                                        fontSize: 48,
                                        fontWeight: FontWeight.w900,
                                        color: Color.fromRGBO(21, 21, 68, 1),
                                      ),
                                    ),
                                    TextSpan(
                                      text: value.onboardScreenIndex == 0
                                          ? 'Track'
                                          : 'Moments',
                                      style: TextStyle(
                                        fontStyle: FontStyle.italic,
                                        fontSize: 48,
                                        fontWeight: FontWeight.w900,
                                        color: Color.fromRGBO(78, 79, 202, 1),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 16),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 32,
                                ),
                                child: Text(
                                  value.onboardScreenIndex == 0
                                      ? 'Organize your daily tasks and never miss a thing. Productivity in its purest form.'
                                      : 'Schedule meetings, celebrations, and important gatherings. Stay ahead with a clear view of your upcoming journey.',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                    color: Color.fromRGBO(93, 95, 104, 1),
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ],
                          ),

                          // TextFormField(
                          //   //controller: _taskTitleController,
                          //   style: TextStyle(fontSize: 18, color: Colors.black87),
                          //   decoration: InputDecoration(
                          //     border: InputBorder.none,
                          //     hintText: 'What needs to be done?',
                          //     hintStyle: TextStyle(
                          //       color: Color(0xFFD0D0E0),
                          //       fontSize: 18,
                          //     ),
                          //     isDense: true,
                          //     contentPadding: EdgeInsets.zero,
                          //   ),
                          // ),
                        ],
                      ),
                    ),
                    SizedBox(),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(32),
                child: Align(
                  alignment: AlignmentDirectional.bottomCenter,
                  child: GestureDetector(
                    onTap: () {
                      if (value.onboardScreenIndex == 0) {
                        value.changeOnboardIndex(index: 1);
                      } else {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (context) => HomeScreen()),
                          (route) => false,
                        );
                        value.saveOnboardStatus();
                      }
                    },
                    child: Container(
                      padding: EdgeInsetsDirectional.symmetric(
                        horizontal: 32,
                        vertical: 20,
                      ),
                      height: 60,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: LinearGradient(
                          colors: [
                            Color.fromRGBO(78, 79, 202, 1),
                            Color.fromRGBO(123, 125, 250, 1),
                          ],
                        ),
                      ),
                      child: Text(
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                        value.onboardScreenIndex == 0 ? 'Next' : 'Get Started',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
