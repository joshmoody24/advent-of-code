any('?', _).
any(C, C) :- C \== '?'.

solve_file(File, Answers, OneLine) :-
    read_file_to_string(File, S, []),
    split_string(S, "\n", "\r", RawLines0),
    (OneLine -> atomics_to_string(RawLines0, R), RawLines = [R];
     RawLines = RawLines0),
    exclude(==(""), RawLines, Lines),
    maplist(solve_line, Lines, Answers).

solve_line(Line, Length) :-
    string_chars(Line, Chars),
    maplist(any, Chars, Instructions),
    once(repeated_prefix_length(Instructions, Length)). % prefixes are generated shortest-first

repeated_prefix_length(Instructions, N) :-
    append(Prefix, _, Instructions),
    Prefix = [_|_],
    repeats(Instructions, Prefix),
    length(Prefix, N).

repeats([], _).
repeats(Full, Prefix) :-
    append(Prefix, Rest, Full),
    repeats(Rest, Prefix).
repeats([H|T], Prefix) :-
    append([H|T], [_|_], Prefix). % leftover prefix of the prefix at the end

part(N) :-
    solve_file("input.txt", Answers, N =:= 2),
    sum_list(Answers, S),
    format("Part ~w: ~w~n", [N, S]).

main :-
    part(1),
    part(2).
