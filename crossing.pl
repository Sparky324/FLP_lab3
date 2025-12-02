opposite(left, right).
opposite(right, left).

safe(state(Farmer, Wolf, Goat, Cabbage)) :-
    not((Goat = Cabbage, Farmer \= Goat)),
    not((Wolf = Goat, Farmer \= Wolf)).

goal(state(right, right, right, right)).

move(state(F, W, G, C), state(F1, W, G, C)) :-
    opposite(F, F1),
    safe(state(F1, W, G, C)).

move(state(F, F, G, C), state(F1, F1, G, C)) :-
    opposite(F, F1),
    safe(state(F1, F1, G, C)).

move(state(F, W, F, C), state(F1, W, F1, C)) :-
    opposite(F, F1),
    safe(state(F1, W, F1, C)).

move(state(F, W, G, F), state(F1, W, G, F1)) :-
    opposite(F, F1),
    safe(state(F1, W, G, F1)).

dfs(Start, Path) :-
    dfs_stack([Start], ReversePath),
    reverse(ReversePath, Path).

dfs_stack([State|Path], [State|Path]) :-
    goal(State).

dfs_stack([State|Path], SolutionPath) :-
    move(State, NextState),
    not(member(NextState, [State|Path])),
    dfs_stack([NextState, State|Path], SolutionPath).

bfs(Start, Path) :-
    bfs_queue([[Start]], ReversePath),
    reverse(ReversePath, Path).

bfs_queue([[State|Path]|_], [State|Path]) :-
    goal(State).

bfs_queue([[State|Path]|Paths], SolutionPath) :-
    findall([NextState, State|Path],
            (move(State, NextState),
             not(member(NextState, [State|Path]))),
            NewPaths),
    append(Paths, NewPaths, UpdatedPaths),
    bfs_queue(UpdatedPaths, SolutionPath).

iddfs(Start, Path) :-
    between(1, 20, Limit),
    depth_limited(Start, [Start], Path, Limit).

depth_limited(State, Path, Path, _) :-
    goal(State).

depth_limited(State, CurrentPath, FinalPath, Limit) :-
    length(CurrentPath, Length),
    Length < Limit,
    move(State, NextState),
    not(member(NextState, CurrentPath)),
    depth_limited(NextState, [NextState|CurrentPath], FinalPath, Limit).

print_path([]).
print_path([State]) :-
    print_state(State),
    write('END'), nl.
print_path([State1, State2|Rest]) :-
    print_state(State1),
    print_move(State1, State2),
    print_path([State2|Rest]).

print_move(State1, State2) :-
    find_moved(State1, State2, What),
    write('Move: '), write(What), nl, nl.

find_moved(state(F1, W1, G1, C1), state(F2, W2, G2, C2), 'farmer alone') :-
    W1 = W2, G1 = G2, C1 = C2, F1 \= F2.

find_moved(state(F1, F1, G1, C1), state(F2, F2, G1, C1), 'farmer with wolf') :-
    F1 \= F2.

find_moved(state(F1, W1, F1, C1), state(F2, W1, F2, C1), 'farmer with goat') :-
    F1 \= F2.

find_moved(state(F1, W1, G1, F1), state(F2, W1, G1, F2), 'farmer with cabbage') :-
    F1 \= F2.

print_state(state(F, W, G, C)) :-
    write('Left:  '),
    (F = left -> write('F ') ; true),
    (W = left -> write('W ') ; true),
    (G = left -> write('G ') ; true),
    (C = left -> write('C ') ; true),
    nl,
    write('Right: '),
    (F = right -> write('F ') ; true),
    (W = right -> write('W ') ; true),
    (G = right -> write('G ') ; true),
    (C = right -> write('C ') ; true),
    nl.

count_steps([_], 0).
count_steps([_,_|T], Steps) :-
    count_steps([_|T], Steps1),
    Steps is Steps1 + 1.

all_solutions(Strategy, Start, Solutions) :-
    findall(Path, call(Strategy, Start, Path), Solutions).

precise_time_solution(Strategy, Start, Steps, TotalTime) :-
    statistics(runtime, [T1|_]),
    repeat_goal(10000, Strategy, Start),
    statistics(runtime, [T2|_]),
    TotalTimeRaw is T2 - T1,
    TotalTime is TotalTimeRaw / 10000,
    call(Strategy, Start, Path),
    count_steps(Path, Steps).

repeat_goal(N, Strategy, Start) :-
    N > 0,
    call(Strategy, Start, _),
    N1 is N - 1,
    repeat_goal(N1, Strategy, Start).
repeat_goal(0, _, _).

simple_time_solution(Strategy, Start, Steps, Time) :-
    statistics(runtime, [T1|_]),
    call(Strategy, Start, Path),
    statistics(runtime, [T2|_]),
    count_steps(Path, Steps),
    Time is T2 - T1.

initial_state(state(left, left, left, left)).

test_all :-
    initial_state(Start),
    
    write('=== DEPTH-FIRST SEARCH ==='), nl, nl,
    (dfs(Start, Path1) -> 
        count_steps(Path1, Steps1),
        write('Steps: '), write(Steps1), write(' moves'), nl, nl,
        print_path(Path1)
    ; write('No solution found'), nl),
    
    nl, write('=== BREADTH-FIRST SEARCH ==='), nl, nl,
    (bfs(Start, Path2) -> 
        count_steps(Path2, Steps2),
        write('Steps: '), write(Steps2), write(' moves'), nl, nl,
        print_path(Path2)
    ; write('No solution found'), nl),
    
    nl, write('=== IDDFS (shortest path) ==='), nl, nl,
    (iddfs(Start, Path3) -> 
        count_steps(Path3, Steps3),
        write('Shortest path: '), write(Steps3), write(' moves'), nl, nl,
        print_path(Path3)
    ; write('No solution found'), nl).

test_with_time :-
    initial_state(Start),
    
    write('Simple performance testing (single run):'), nl, nl,
    
    (simple_time_solution(dfs, Start, Steps1, Time1) ->
        write('DFS:   Moves='), write(Steps1), write(', Time='), write(Time1), write(' ms'), nl
    ; write('DFS: No solution'), nl),
    
    (simple_time_solution(bfs, Start, Steps2, Time2) ->
        write('BFS:   Moves='), write(Steps2), write(', Time='), write(Time2), write(' ms'), nl
    ; write('BFS: No solution'), nl),
    
    (simple_time_solution(iddfs, Start, Steps3, Time3) ->
        write('IDDFS: Moves='), write(Steps3), write(', Time='), write(Time3), write(' ms'), nl
    ; write('IDDFS: No solution'), nl).

precise_test_with_time :-
    initial_state(Start),
    
    write('Precise performance testing (10000 iterations average):'), nl, nl,
    
    (precise_time_solution(dfs, Start, Steps1, Time1) ->
        write('DFS:   Moves='), write(Steps1), 
        write(', Average Time='), format('~6f', [Time1]), write(' ms'), nl
    ; write('DFS: No solution'), nl),
    
    (precise_time_solution(bfs, Start, Steps2, Time2) ->
        write('BFS:   Moves='), write(Steps2),
        write(', Average Time='), format('~6f', [Time2]), write(' ms'), nl
    ; write('BFS: No solution'), nl),
    
    (precise_time_solution(iddfs, Start, Steps3, Time3) ->
        write('IDDFS: Moves='), write(Steps3),
        write(', Average Time='), format('~6f', [Time3]), write(' ms'), nl
    ; write('IDDFS: No solution'), nl).

quick_test :-
    initial_state(Start),
    write('Finding shortest solution:'), nl,
    iddfs(Start, Path),
    count_steps(Path, Steps),
    write('Shortest solution: '), write(Steps), write(' moves'), nl, nl,
    print_path(Path).

simple_test :-
    initial_state(Start),
    iddfs(Start, Path),
    write('Solution found with '),
    count_steps(Path, Steps),
    write(Steps), write(' moves.'), nl.

analyze_all_solutions :-
    initial_state(S),
    
    write('=== Analysis of all solutions ==='), nl, nl,
    
    setof(P, dfs(S, P), AllPaths),
    length(AllPaths, TotalSolutions),
    
    write('Total unique solutions: '), write(TotalSolutions), nl, nl,
    
    maplist(compute_steps, AllPaths, StepsList),
    pairs_keys_values(Pairs, StepsList, AllPaths),
    keysort(Pairs, SortedPairs),
    
    write_all_solutions(SortedPairs, 1).

compute_steps(Path, Steps) :-
    count_steps(Path, Steps).

write_all_solutions([], _).
write_all_solutions([Steps-_Path|Rest], N) :-
    write('Solution '), write(N), write(': '), write(Steps), write(' steps'), nl,
    N1 is N + 1,
    write_all_solutions(Rest, N1).

comprehensive_performance_test :-
    initial_state(_Start),
    
    write('=== Comprehensive Performance Test ==='), nl, nl,
    
    write('1. Single execution times:'), nl,
    test_with_time,
    nl,
    
    write('2. Average times (10000 executions):'), nl,
    precise_test_with_time,
    nl,
    
    write('3. Finding all solutions:'), nl,
    analyze_all_solutions.

run_all_tests :-
    write('Running all tests...'), nl, nl,
    test_all,
    nl,
    comprehensive_performance_test.