:- module(routes, []).

:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_json)).
:- use_module(library(http/http_header)).
:- use_module(library(http/http_session)).
:- use_module(library(http/http_files)).

:- use_module(storage).
:- use_module(auth).
:- use_module(expert_rules).

% Serve static files from /static (use absolute path to avoid cwd issues)
:- http_handler(root(static), http_reply_from_files('c:/Users/MOKOPANE/Desktop/[Projects]/mfs-loan-system/static', []), [prefix]).

% Single page entry
:- http_handler(root(.), index_handler, []).

index_handler(_Request) :-
    % Redirect directly to login page
    format('Content-type: text/html~n~n'),
    format('<!doctype html><html><head><meta http-equiv="refresh" content="0;url=/static/login.html"></head><body>If you are not redirected, <a href="/static/login.html">click here</a>.</body></html>').

% API handlers
:- http_handler(root(api/register), register_handler, []).
:- http_handler(root(api/login), login_handler, []).
:- http_handler(root(api/apply), apply_handler, []).
:- http_handler(root(api/applications), applications_handler, []).
:- http_handler(root(api/stats), stats_handler, []).

register_handler(Request) :-
    http_read_json_dict(Request, Body),
    (   create_user(Body, Response)
    ->  reply_json_dict(_{status:ok, user:Response})
    ;   reply_json_dict(_{status:error, message:'Registration failed'}, [status(400)])
    ).

login_handler(Request) :-
    http_read_json_dict(Request, Body),
    (   login_user(Body.email, Body.password, Token, User)
    ->  reply_json_dict(_{status:ok, token:Token, user:User})
    ;   reply_json_dict(_{status:error, message:'Invalid credentials'}, [status(401)])
    ).

apply_handler(Request) :-
    % Require Authorization: Bearer <token>
    (   memberchk(authorization(AuthHeader), Request)
    ->  true
    ;   AuthHeader = ''
    ),
    (   auth_token_user(AuthHeader, UserId)
    ->  true
    ;   (reply_json_dict(_{status:error,message:'Unauthorized'}, [status(401)]), !, fail)
    ),
    http_read_json_dict(Request, AppBody),
    % attach owner
    App0 = AppBody.put(_{owner:UserId, created_at:now}),
    evaluate_application(App0, Decision, Score, Explanation),
    add_application(App0.put(_{decision:Decision, score:Score, explanation:Explanation}), _Id),
    reply_json_dict(_{status:ok, decision:Decision, score:Score, explanation:Explanation}).

applications_handler(Request) :-
    % Admin sees all, user sees own
    (   memberchk(authorization(AuthHeader), Request)
    ->  true
    ;   AuthHeader = ''
    ),
    (   auth_token_user(AuthHeader, UserId)
    ->  (   user_role(UserId, 'admin')
        ->  get_all_applications(Apps), reply_json_dict(_{status:ok, applications:Apps})
        ;   get_applications_by_owner(UserId, Apps), reply_json_dict(_{status:ok, applications:Apps})
        )
    ;   reply_json_dict(_{status:error,message:'Unauthorized'}, [status(401)])
    ).

stats_handler(Request) :-
    (   memberchk(authorization(AuthHeader), Request)
    ->  true
    ;   AuthHeader = ''
    ),
    (   auth_token_user(AuthHeader, UserId), user_role(UserId, 'admin')
    ->  compute_stats(Stats), reply_json_dict(_{status:ok, stats:Stats})
    ;   reply_json_dict(_{status:error,message:'Forbidden'}, [status(403)])
    ).
