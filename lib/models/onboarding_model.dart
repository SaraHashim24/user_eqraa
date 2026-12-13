class OnboardingModel {
  final String image;
  final String description;

  const OnboardingModel({
    required this.image,
    required this.description,
  });
}

const onboardingList = [
  OnboardingModel(
    image: 'assets/images/onboarding1.jpg',
    description:
        'Explore a wide collection of books and find your next favorite read.',
  ),
  OnboardingModel(
    image: 'assets/images/onboarding2.jpg',
    description: 'Choose the borrowing period that suits you, with ease.',
  ),
  OnboardingModel(
    image: 'assets/images/onboarding3.jpg',
    description: 'Follow your request step by step until it reaches you.',
  ),
];