:- use_module(library(crypto)).
:- use_module(library(json)).

% Initialize demo users with proper password hashing
init_demo_users :-
    % Hash passwords
    crypto_data_hash("admin123", AdminHash, [algorithm(sha256)]),
    crypto_data_hash("user123", UserHash, [algorithm(sha256)]),
    
    % Create user objects
    AdminUser = _{
        id: 1,
        email: "admin@mfs.com",
        name: "Admin User",
        password_hash: AdminHash,
        role: "admin"
    },
    
    RegularUser = _{
        id: 2,
        email: "user@mfs.com",
        name: "Regular User",
        password_hash: UserHash,
        role: "user"
    },
    
    % Write to users.json
    Users = [AdminUser, RegularUser],
    UsersFile = 'data/users.json',
    open(UsersFile, write, Out, [encoding(utf8)]),
    json_write_dict(Out, Users, [width(0)]),
    close(Out),
    
    format('Demo users created successfully!~n'),
    format('Admin: admin@mfs.com / admin123~n'),
    format('User: user@mfs.com / user123~n'),
    
    % Initialize empty loan applications file
    AppsFile = 'data/loan_applications.json',
    open(AppsFile, write, OutApps, [encoding(utf8)]),
    json_write_dict(OutApps, [], [width(0)]),
    close(OutApps),
    format('Loan applications file initialized.~n').

% Run initialization
:- initialization(init_demo_users, main).

