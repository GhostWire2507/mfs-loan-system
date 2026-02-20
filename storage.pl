:- module(storage, [read_users/1, write_users/1, read_apps/1, write_apps/1,
                    add_user/1, find_user_by_email/2, add_application/2,
                    get_all_applications/1, get_applications_by_owner/2, update_application/2, compute_stats/1]).

:- use_module(library(json)).

users_file('c:/Users/MOKOPANE/Desktop/[Projects]/mfs-loan-system/data/users.json').
apps_file('c:/Users/MOKOPANE/Desktop/[Projects]/mfs-loan-system/data/loan_applications.json').

read_json_file(Path, Term) :-
    (   exists_file(Path)
    ->  open(Path, read, In, [encoding(utf8)]),
        json_read_dict(In, Term),
        close(In)
    ;   Term = []
    ).

write_json_file(Path, Term) :-
    open(Path, write, Out, [encoding(utf8)]),
    json_write_dict(Out, Term, [width(0)]),
    close(Out).

read_users(U) :- users_file(P), read_json_file(P, U0), (is_list(U0) -> U = U0 ; U = U0.users).
write_users(U) :- users_file(P), write_json_file(P, U).

read_apps(A) :- apps_file(P), read_json_file(P, A0), (is_list(A0) -> A = A0 ; A = A0.apps).
write_apps(A) :- apps_file(P), write_json_file(P, A).

add_user(User) :-
    read_users(Users),
    (   Users = [] -> NewId = 1 ; last(Users, Last), (get_dict(id, Last, LastId) -> NewId is LastId + 1 ; NewId = 1)),
    User1 = User.put(_{id:NewId}),
    append(Users, [User1], NewUsers),
    write_users(NewUsers).

find_user_by_email(Email, User) :- read_users(Users), member(User, Users), User.email = Email.

add_application(App, Id) :-
    read_apps(Apps),
    (   Apps = [] -> NewId = 1 ; last(Apps, Last), (get_dict(id, Last, LastId) -> NewId is LastId + 1 ; NewId = 1)),
    App1 = App.put(_{id:NewId}),
    append(Apps, [App1], NewApps),
    write_apps(NewApps),
    Id = NewId.

get_all_applications(Apps) :- read_apps(Apps).

get_applications_by_owner(Owner, Apps) :- read_apps(All), include({Owner}/[A]>> (get_dict(owner,A,Owner)), All, Apps).

update_application(Id, New) :- read_apps(All), maplist({Id,New}/[A,B]>>((get_dict(id,A,Id) -> B = New ; B = A)), All, Updated), write_apps(Updated).

compute_stats(Stats) :-
    read_apps(Apps),
    length(Apps, Total),
    include([A]>>A.decision == "approved", Apps, Approved), length(Approved, ApprovedCount),
    include([A]>>A.decision == "rejected", Apps, Rejected), length(Rejected, RejectedCount),
    include([A]>>A.decision == "conditional approved", Apps, Cond), length(Cond, CondCount),
    (Total =:= 0 -> ApprovalRate = 0 ; ApprovalRate is (ApprovedCount/Total)*100),
    Stats = _{total:Total, approved:ApprovedCount, conditional:CondCount, rejected:RejectedCount, approval_rate:ApprovalRate}.
