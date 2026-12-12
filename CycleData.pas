{
    Cette unité stocke les paramètres du cycle et sa progression (session, phase, état).
}
unit CycleData;

interface 
    type 
        { Le mode d'un cycle. }
        TMode = (
            CUSTOM, //< Les durées sont choisies par l'utilisateur.
            POMODORO, //< Le cycle Pomodoro classique.
            NONE_MODE //< Valeur par défaut.
        );

        { La phase de la session dans laquelle se trouve actuellement l'utilisateur. }
        TPhaseSession = (
            FOCUS, //< Phase de concentration.
            SHORT_BREAK, //< Pause courte.
            LONG_BREAK, //< Pause longue.
            NONE_PHASESESSION //< Valeur par défaut.
        );

        { L'état du cycle dans lequel se trouve actuellement l'utilisateur. }
        TState = (
            NOT_STARTED, //< Le cycle n'a pas encore été démarré.
            IN_PROGRESS, //< Le cycle est en cours.
            FINISHED, //< Le cycle a été terminé.
            ABANDONED, //< Le cycle a été abandonné.
            NONE_STATE //< Valeur par défaut.
        );

        { Description complète d'un cycle. }
        TCycle = Record
            mode: TMode;
            focusDuration, shortBreakDuration, longBreakDuration,
            nbSessionsBeforeLongBreak, currentSession: LongInt;
            currentPhase: TPhaseSession;
            state: TState;
        end;

    { Crée un nouveau cycle, prêt à être démarré.
    Le cycle commence à l'état NOT_STARTED, à la session 0 et à la phase FOCUS.
    @param mode                       Le mode du cycle (CUSTOM ou POMODORO).
    @param focusDuration              Durée d'une phase de concentration (doit être > 0 pour pouvoir démarrer le cycle).
    @param shortBreakDuration         Durée d'une pause courte.
    @param longBreakDuration          Durée d'une pause longue.
    @param nbSessionsBeforeLongBreak  Nombre de sessions de concentration avant chaque pause longue (0 = pas de pause longue).
    @returns le cycle initialisé.}
    function initialiseCycle(mode: TMode; focusDuration, shortBreakDuration, longBreakDuration,
            nbSessionsBeforeLongBreak: LongInt): TCycle;
    
    { @param cycle  Le cycle à consulter.
    @returns le mode (CUSTOM ou POMODORO) du cycle. }
    function getMode(cycle: Tcycle): TMode;

    { @param cycle  Le cycle à consulter.
    @returns Le numéro de la session de concentration en cours (0 si le cycle n'est pas démarré). }
    function getCurrentSession(cycle: TCycle): LongInt;

    { @param cycle  Le cycle à consulter.
    @returns La phase en cours (FOCUS, SHORT_BREAK ou LONG_BREAK). }
    function getCurrentPhase(cycle: Tcycle): TPhaseSession;

    { @param cycle  Le cycle à consulter.
    @returns La durée de la phase en cours, tirée du paramètre correspondant (concentration, pause courte ou pause longue). }
    function getCurrentPhaseDuration(cycle: Tcycle): LongInt;

    { @param cycle  Le cycle à consulter.
    @returns L'état global du cycle (NOT_STARTED, IN_PROGRESS, FINISHED ou ABANDONED). }
    function getState(cycle: Tcycle): TState;

    { Démarre le cycle : passe à la session 1, à la phase FOCUS et à l'état IN_PROGRESS.
    Ne fait rien si l'état n'est pas NOT_STARTED ou si focusDuration n'est pas strictement positif.
    @param cycle Le cycle à démarrer (modifié)}
    procedure startCycle(var cycle: TCycle);

    { Passe à la phase suivante. Ne fait rien si l'état n'est pas IN_PROGRESS.
    Depuis FOCUS : passe à LONG_BREAK si nbSessionsBeforeLongBreak > 0 et que currentSession est un multiple de cette valeur, sinon à SHORT_BREAK.
    Depuis une pause : retourne à FOCUS et incrémente currentSession.
    @param cycle Le cycle à faire avancer (modifié). }
    procedure nextPhase(var cycle: TCycle);

    { Marque le cycle comme FINISHED. Ne fait rien si l'état n'est pas IN_PROGRESS.
    @param cycle Le cycle à terminer (modifié). }
    procedure finishCycle(var cycle: TCycle);

    { Abandonne le cycle : passe à l'état ABANDONED.
Le numéro de session est conservé, pour savoir combien de sessions ont été terminées avant l'abandon.
@param cycle Le cycle à abandonner (modifié). }
    procedure abandonCycle(var cycle: Tcycle);

implementation 

    function initialiseCycle(mode: TMode; focusDuration, shortBreakDuration, longBreakDuration, nbSessionsBeforeLongBreak: LongInt): TCycle;
    var cycle: Tcycle;
    begin 
        cycle.mode := mode;
        cycle.focusDuration := focusDuration;
        cycle.shortBreakDuration := shortBreakDuration;
        cycle.longBreakDuration := longBreakDuration;
        cycle.nbSessionsBeforeLongBreak := nbSessionsBeforeLongBreak;
        cycle.currentSession := 0;
        cycle.state := NOT_STARTED;
        cycle.currentPhase := FOCUS;

        initialiseCycle := cycle;
    end;

{---ACCESSEURS---}
    function getMode(cycle: Tcycle): TMode;
    begin
        getMode := cycle.mode;
    end;

    function getCurrentSession(cycle: TCycle): LongInt;
    begin
        getCurrentSession := cycle.currentSession;                  
    end;

    function getCurrentPhase(cycle: Tcycle): TPhaseSession;
    begin
        getCurrentPhase := cycle.currentPhase;
    end;

    function getCurrentPhaseDuration(cycle: Tcycle): LongInt;
    begin
        if getCurrentPhase(cycle) = FOCUS then
            getCurrentPhaseDuration := cycle.focusDuration
        else if getCurrentPhase(cycle) = SHORT_BREAK then
            getCurrentPhaseDuration := cycle.shortBreakDuration
        else 
            getCurrentPhaseDuration := cycle.longBreakDuration;
    end;

    function getState(cycle: Tcycle): TState;
    begin
        getState := cycle.state;
    end;

{---MANIPULATIONS---}
    procedure startCycle(var cycle: TCycle);
    begin
        {on ne demarre que depuis NOT_STARTED, et seulement si la duree de concentration est valide}
        if (cycle.state = NOT_STARTED) and (cycle.focusDuration > 0) then
        begin
            cycle.currentSession := 1;
            cycle.currentPhase := FOCUS;
            cycle.state := IN_PROGRESS;
        end;
    end;

    procedure nextPhase(var cycle: TCycle);
    begin
        if cycle.state = IN_PROGRESS then
        begin
            if cycle.currentPhase = FOCUS then
            begin
                {pause longue apres chaque Nieme session de concentration, pause courte sinon}
                if (cycle.nbSessionsBeforeLongBreak > 0) and
                   (cycle.currentSession mod cycle.nbSessionsBeforeLongBreak = 0) then
                    cycle.currentPhase := LONG_BREAK
                else
                    cycle.currentPhase := SHORT_BREAK;
            end
            else
            begin
                {retour d'une pause quelconque : nouvelle session de concentration }
                cycle.currentPhase := FOCUS;
                cycle.currentSession := cycle.currentSession + 1;
            end;
        end;
    end;

    procedure finishCycle(var cycle: TCycle);
    begin
    if cycle.state = IN_PROGRESS then
            cycle.state := FINISHED;
    end;

    procedure abandonCycle(var cycle: Tcycle);
    begin
        {abandon : la session en cours est conservee pour compter les sessions terminees }
        cycle.state := ABANDONED;
    end;

    end.