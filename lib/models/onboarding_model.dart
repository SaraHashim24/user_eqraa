class OnboardingModel {
  final String image;
  final String descriptionKey;

  const OnboardingModel({required this.image, required this.descriptionKey});
}

const onboardingList = [
  OnboardingModel(
    image: 'assets/images/onboarding1.jpg',
    descriptionKey: 'onboarding_1',
  ),
  OnboardingModel(
    image: 'assets/images/onboarding2.jpg',
    descriptionKey: 'onboarding_2',
  ),
  OnboardingModel(
    image: 'assets/images/onboarding3.jpg',
    descriptionKey: 'onboarding_3',
  ),
];
