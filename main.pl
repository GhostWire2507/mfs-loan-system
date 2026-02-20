:- module(main, [start_server/0]).

:- use_module(library(http/thread_httpd)).
:- use_module(library(http/http_dispatch)).

% Load the local routes module by name (avoid hard-coded absolute paths)
:- use_module(routes).

start_server :-
    Port = 8080,
    format('Starting MFS Intelligent Loan Assessment & Management System on port ~w~n', [Port]),
    http_server(http_dispatch, [port(Port)]).
