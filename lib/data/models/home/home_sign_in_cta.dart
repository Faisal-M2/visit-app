/// Copy for the sign-in call-to-action card shown to guests on Home.
class HomeSignInCta {
  const HomeSignInCta({
    required this.greeting,
    required this.title,
    required this.summary,
    required this.buttonLabel,
  });

  final String greeting;
  final String title;
  final String summary;
  final String buttonLabel;
}
