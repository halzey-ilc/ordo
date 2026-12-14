/// Свой профиль: имя, фото и видимость для магазинов.
library;

export 'data/profile_providers.dart'
    show myProfileProvider, profileRepositoryProvider;
export 'domain/profile.dart'
    show
        AccountKind,
        Nickname,
        NicknameFailure,
        NicknameProblem,
        Profile,
        ProfileRepository;
export 'presentation/nickname_field.dart' show NicknameField;
export 'presentation/profile_screen.dart' show ProfileScreen;
