:- dynamic cell/3.

% input

load(File) :-
    retractall(cell(_, _, _)),
    read_file_to_string(File, S, []),
    split_string(S, "\n", "\r", Rows),
    forall(( nth0(Y, Rows, Row),
             string_chars(Row, Chars),
             nth0(X, Chars, C) ),
           assertz(cell(X, Y, C))).

% solution

vertex(X, Y) :-
    cell(X, Y, '#').

square(p(X1, Y1), p(X2, Y2), p(X3, Y3), p(X4, Y4)) :-
    vertex(X1, Y1),
    vertex(X2, Y2),
    DX is X2 - X1,
    DY is Y2 - Y1,
    DX > 0,
    DY >= 0,
    X3 is X2 + DY,
    X4 is X3 - DX,
    Y3 is Y2 - DX,
    Y4 is Y3 - DY,
    % much faster when the filters above run first
    vertex(X3, Y3),
    vertex(X4, Y4).

axis_aligned_square(p(X1, Y1), p(X2, Y2)) :-
    square(p(X1, Y1), p(X2, Y1), p(X2, Y2), p(X1, Y2)).

main :-
    load("input.txt"),
    aggregate_all(count, axis_aligned_square(_, _), N1),
    format("Part 1: ~w~n", [N1]),
    aggregate_all(count, square(_, _, _, _), N2),
    format("Part 2: ~w~n", [N2]).
