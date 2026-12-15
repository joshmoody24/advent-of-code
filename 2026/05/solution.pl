:- use_module(library(dcg/basics)).

% Input parsing

buttons([]) --> [].
buttons([B|Bs]) -->
    button_declaration(B),
    !,
    whites,
    buttons(Bs).

button_declaration(Content) -->
    "[",
    button(Content),
    "]".

button(append(N)) --> integer(N).
button(multiply(N)) --> "*", integer(N).
button(divide(N)) --> "/", integer(N).
button(replace(A, B)) --> integer(A), "->", integer(B).
button(oct) --> "oct".
button(backspace) --> "bksp".

read_buttons(File, Bs) :-
    read_file_to_codes(File, Codes, []),
    phrase((blanks, buttons(Bs), blanks), Codes).

replace_all(S, Old, New, R) :-
    atomic_list_concat(Parts, Old, S),
    atomic_list_concat(Parts, New, A),
    atom_string(A, R).

apply_button(append(N), Input, Output) :-
    number_chars(Input, Cs0),
    number_chars(N, NChars),
    append(Cs0, NChars, Cs1),
    number_chars(Output, Cs1).

apply_button(multiply(N), Input, Output) :-
    Output is Input * N.

apply_button(divide(N), Input, Output) :-
    Output is Input // N.

apply_button(replace(A, B), Input, Output) :-
    number_string(Input, InputStr),
    number_string(A, AStr),
    number_string(B, BStr),
    replace_all(InputStr, AStr, BStr, OutputStr),
    number_string(Output, OutputStr).

apply_button(oct, Input, Output) :-
    format(string(S), "~8r", [Input]),
    number_string(Output, S).

apply_button(backspace, Input, Output) :-
    Output is Input // 10.

apply_button_clamped(Button, Input, Output, Part) :-
    apply_button(Button, Input, OutputRaw),
    (Part =:= 1 -> Output = OutputRaw ; four_digits(OutputRaw), Output = OutputRaw).

apply_buttons(InputNumbers, Buttons, OutputNumbers, Part) :-
    findall(Result,
            (
                (
                    member(B, Buttons),
                    member(Input, InputNumbers),
                    apply_button_clamped(B, Input, Result, Part)
                );
                member(Result, InputNumbers)),
            UnsortedResults),
    sort(UnsortedResults, OutputNumbers).

apply_buttons_n(InputNumbers, Buttons, OutputNumbers, 1, Part) :-
    apply_buttons(InputNumbers, Buttons, OutputNumbers, Part).

apply_buttons_n(InputNumbers, Buttons, OutputNumbers, N, Part) :-
    apply_buttons(InputNumbers, Buttons, IntermediateNumbers, Part),
    N0 is N - 1,
    apply_buttons_n(IntermediateNumbers, Buttons, OutputNumbers, N0, Part).

max_presses(Part, Presses) :-
    Part =:= 1 -> Presses = 3 ; Presses = 100.

four_digits(N) :-
    between(0, 9999, N).

part(Part, Buttons) :-
    max_presses(Part, Presses),
    apply_buttons_n([0], Buttons, OutputNumbers, Presses, Part),
    aggregate_all(sum(X), member(X, OutputNumbers), Sum),
    print(Sum), nl.

main :-
    read_buttons("input.txt", Buttons),
    print(Buttons), nl,
    part(1, Buttons),
    part(2, Buttons).
