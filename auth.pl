:- module(auth, [create_user/2, login_user/4, auth_token_user/2, user_role/2]).

:- use_module(storage).
:- use_module(library(crypto)).
:- use_module(library(uuid)).

:- dynamic session_token/2.

hash_password(Password, Hash) :-
    % Use sha256 for a simple hashed password (sufficient for demo)
    crypto_data_hash(Password, Hash, [algorithm(sha256)]).

create_user(Req, UserOut) :-
    Email = Req.get(email),
    (   find_user_by_email(Email, _) -> fail ; true),
    hash_password(Req.get(password), H),
    Role = (get_dict(role, Req, 'user') ; 'user'),
    User = _{email:Email, name:Req.get(name), password_hash:H, role:Role},
    add_user(User),
    UserOut = User.put(_{password_hash: "[protected]"}).

login_user(Email, Password, Token, UserOut) :-
    find_user_by_email(Email, User),
    PasswordHash = User.password_hash,
    crypto_data_hash(Password, PH, [algorithm(sha256)]),
    % Convert both to atoms for comparison (handles string/atom mismatch)
    (atom(PH) -> PH_Atom = PH ; atom_string(PH_Atom, PH)),
    (atom(PasswordHash) -> Hash_Atom = PasswordHash ; atom_string(Hash_Atom, PasswordHash)),
    (PH_Atom == Hash_Atom),
    uuid(Token),
    assertz(session_token(Token, User.id)),
    UserOut = User.put(_{password_hash: "[protected]"}).

auth_token_user(AuthorizationHeader, UserId) :-
    % Accept 'Bearer TOKEN' or raw token
    (   atom(AuthorizationHeader) -> atom_string(AuthorizationHeader, HeaderStr) ; HeaderStr = AuthorizationHeader ),
    (   sub_string(HeaderStr, 0, 7, _, "Bearer ")
    ->  sub_string(HeaderStr, 7, _, 0, TokenStr)
    ;   TokenStr = HeaderStr
    ),
    % Convert token to atom for lookup
    (   atom(TokenStr) -> Token = TokenStr ; atom_string(Token, TokenStr) ),
    session_token(Token, UserId).

user_role(UserId, Role) :- read_users(Users), member(U, Users), get_dict(id, U, UserId), get_dict(role, U, Role).
