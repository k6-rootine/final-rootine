{
Cette unité gère toute l'interface avec l'utilisateur : l'affichage des écrans dans le terminal et la lecture au clavier. @br
Les procédures sont regroupées par préfixe : @br
    + display : dessine un écran complet puis (généralement) attend la réponse de l'utilisateur @br
    + render : redessine uniquement une zone de l'écran de session, sans attendre @br
    + poll : lit le clavier sans attendre @br
Tous les écrans sont dessinés dans une fenêtre du terminal de 121 x 35, entourée d'un cadre. Le texte est blanc par défaut. @br
}
unit IHM;

interface
uses 
    UserData, TreeData, CycleData, FileManager, crt, SysUtils, Utilities;

type
    { Le choix de l'utilisateur dans le menu de démarrage. }
    TStartChoice = (
        IMPORT, //> Importer un profil existant.
        REGISTER, //> Créer un nouveau profil.
        QUIT_START, //> Quitter le programme.
        NONE_START //> Aucun choix.
    );

    { Le choix de l'utilisateur dans le menu principal. }    
    TMainMenuChoice = (
        VIEW_PROFILE, //> Voir le profil et les statistiques.
        VIEW_FOREST, //> Voir la forêt.
        LOGOUT, //> Se déconnecter et revenir au menu de démarrage.
        START, //> Démarrer une session de travail.
        QUIT_MAINMENU, //> Quitter le programme.
        NONE_MAINMENU //> Aucun choix.
    );

    { Le choix de l'utilisateur après avoir sélectionné une espèce d'arbre }    
    TTreeChoice = (
        CONFIRM_TREE, //> Utiliser cet arbre.
        PREVIEW_TREE, //> Voir un aperçu de l'arbre entièrement poussé.
        CANCEL_TREE, //> Revenir à la liste des espèces ou revenir à l'écran de session quand le temps de la pause est écoulé.
        NONE_TREECHOICE //> Aucun choix.
    );

    { Une action de l'utilisateur sur l'écran de session }
    TSessionAction = (
        TOGGLE_PAUSE, //> Mettre en pause ou reprendre le minuteur.
        QUIT_SESSION, //> Quitter la session.
        CHANGE_TREE, //> Changer d'arbre (uniquement pendant une pause).
        SKIP_PHASE, //> Passer à la session suivante (uniquement pendant une pause). 
        NONE_SESSIONACTION //> Aucune action.
    );

    { La réponse de l'utilisateur à la confirmation pour quitter la session. }    
    TQuitAnswer = (
        QUIT_YES, //> Quitter. L'arbre en cours meurt. 
        QUIT_NO, //> Continuer la session.
        QUIT_PENDING //> Pas encore de réponse. 
    );

{ 
    @abstract(Affiche le menu de démarrage)
    @param choice Le choix de l'utilisateur
}
procedure displayStartMenu(var choice: TStartChoice);

{
    @abstract(Affiche le menu principal)
    @param choice Le choix de l'utilisateur
    @param user L'utilisateur connecté
}
procedure displayMainMenu(var choice: TMainMenuChoice; user: TUser);

{
    @abstract(Demande le nom d'utilisateur pour importer le profil)
    Le nom saisi est converti automatiquement en minuscules. 
    Si l'utilisateur n'existe pas, un message d'erreur s'affiche et le nom est redemandé, jusqu'à ce qu'il existe ou qu'une entrée vide soit validée.
    @param username Le nom d'utilisateur d'un compte existant, ou une chaîne vide si l'utilisateur a annulé
}
procedure displayLogin(var username: String);

{
    @abstract(Demande les informations d'un nouveau compte)
    Il y a des conditions imposées sur les informations. @br
    Si l'utilisateur ne les suit pas, des messages d'erreur s'affichent et l'information est redemandée, jusqu'à ce que les entrées soient validées. @br
    Le nom d'utilisateur est converti automatiquement en minuscules. 
    @param firstname Le prénom saisi, peut être vide
    @param username Le nom d'utilisateur saisi. Si vide, l'inscription est annulée
    @param description La description saisie, peut être vide
}
procedure displayRegister(var firstname, username, description: String);

{
    @abstract(Affiche le profil et les statistiques de l'utilisateur)
    @param user L'utilisateur dont on affiche le profil
}
procedure displayProfile(user: TUser);

{
    @abstract(Affiche la forêt de l'utilisateur)
    @param forest La forêt de l'utilisateur
    @param idx Le numéro de l'espèce choisie dans la forêt
}
procedure displayForestOverview(forest: TForest; var idx: LongInt);

{
    @abstract(Affiche un arbre entièrement poussé avec son nom et sa description)
    @param tree L'arbre à afficher
    @param deadline La fin de la pause, en ms, ou 0 s'il n'y a pas de limite de temps
    @param timedOut Vrai si l'attente s'est arrêtée parce que le temps est écoulé. Faux si une touche a été pressée.
}
procedure displayTreeFull(tree: TTree; deadline: Int64; var timedOut: Boolean);

{
    @abstract(Affiche le choix du mode de cycle)
    @param mode Le mode choisi, ou NONE_MODE si l'utilisateur revient en arrière
}
procedure displayCycleModeMenu(var mode: TMode);

{
    @abstract(Demande les paramètres d'un cycle personnalisé puis les fait confirmer)
    @param focusDuration La durée d'une session de concentration, en secondes
    @param shortBreakDuration La durée d'une pause courte, en secondes
    @param longBreakDuration La durée d'une pause longue, en secondes
    @param nbSessionsBeforeLongBreak Le nombre de sessions de concentration avant une pause longue
    @param confirmed Vrai si l'utilisateur a confirmé. Faux s'il a annulé et les valeurs renvoyées ne doivent alors pas être utilisées
}
procedure displayCustomConfiguration(var focusDuration, shortBreakDuration, longBreakDuration, nbSessionsBeforeLongBreak: LongInt; var confirmed: Boolean);

{
    @abstract(Affiche les paramètres du mode Pomodoro et demande de les confirmer)
    @param focusDuration La durée d'une session de concentration, en minutes
    @param shortBreakDuration La durée d'une pause courte, en minutes
    @param longBreakDuration La durée d'une pause longue, en minutes
    @param nbSessionsBeforeLongBreak Le nombre de sessions de concentration avant une pause longue
    @param confirmed Vrai si l'utilisateur a confirmé. Faux s'il a annulé
}
procedure displayPomodoroConfiguration(focusDuration, shortBreakDuration, longBreakDuration, nbSessionsBeforeLongBreak: LongInt; var confirmed: Boolean);

{
    @abstract(Affiche la liste des espèces disponibles et demande laquelle faire pousser)
    @param species La liste des noms d'espèces disponibles
    @param choice Le numéro de l'espèce choisie dans la liste, ou 0 si l'utilisateur revient en arrière ou si le temps est écoulé
    @param deadline La fin de la pause, en ms, ou 0 s'il n'y a pas de limite de temps
    @param timedOut Vrai si la saisie s'est arrêtée parce que le temps est écoulé.
}
procedure displayTreeList(species: TStringArray; var choice: LongInt; deadline: Int64; var timedOut: Boolean);

{
    @abstract(Affiche le choix à faire après avoir sélectionné une espèce)
    @param speciesName Le nom de l'espèce choisie, affiché dans le titre
    @param action Le choix de l'utilisateur
    @param deadline La fin de la pause, en ms, ou 0 s'il n'y a pas de limite de temps
    @param timedOut Vrai si le temps est écoulé avant qu'une touche valide soit pressée
}
procedure displayTreeChoice(speciesName: String; var action: TTreeChoice; deadline: Int64; var timedOut: Boolean);

{
    @abstract(Dessine l'arbre dans sa zone dédiée)
    L'arbre est dessiné caractère par caractère, chacun avec sa couleur. La couleur par défaut est rétablie ensuite.
    @param tree L'arbre à dessiner
    @param treePhase Le numéro de la phase de croissance à dessiner
}
procedure renderTreeArea(tree: TTree; treePhase: LongInt);

{
    @abstract(Dessine l'horloge dans sa zone dédiée)
    Le temps est affiché en grands chiffres sous la forme mm:ss. Seule la zone de l'horloge est modifiée.
    @param time Le temps à afficher, en secondes
}
procedure renderClockArea(time: LongInt);

{
    @abstract(Dessine la liste des touches disponibles dans sa zone dédiée)
    @param sessionPhase La phase de la session en cours
}
procedure renderInstructionsArea(sessionPhase: TPhaseSession);

{
    @abstract(Lit une action de l'utilisateur sur l'écran de session, sans attendre)
    @param sessionPhase La phase de la session en cours
    @param action L'action demandée
}
procedure pollSessionInput(sessionPhase: TPhaseSession; var action: TSessionAction);

{
    @abstract(Affiche le résumé à la fin d'un cycle et attend une touche)
    @param cycle Le cycle qui vient de se terminer
}
procedure displayCycleEnd(cycle: TCycle);

{
    @abstract(Affiche la confirmation pour quitter la session pendant une session de concentration)
}
procedure displayQuitConfirmation();

{
    @abstract(Lit la réponse à la confirmation pour quitter la session, sans attendre)
    @param answer La réponse
}
procedure pollQuitConfirmation(var answer: TQuitAnswer);

{
    @abstract(Affiche l'écran de déconnexion et attend une touche)
}
procedure displayLogout();

{
    @abstract(Affiche l'écran de fin du programme et attend une touche)
}
procedure displayQuit();

{
    @abstract(Dessine le cadre autour de tout l'écran)
}
procedure renderOuterBorder();

{
    @abstract(Dessine les lignes de séparation de l'écran de session)
}
procedure renderInnerBorder();

{
    @abstract(Prépare un nouvel écran : efface tout, puis dessine le logo, le cadre, et un titre)
    @param heading Le titre à afficher
}
procedure renderScreenHeader(heading: String);

{
    @abstract(Prépare le terminal au démarrage du programme)
}
procedure initialiseScreen();

{
    @abstract(Affiche les informations de la session dans sa zone dédiée)
    @param phase La phase de la session en cours
    @param session Le numéro de la session de concentration en cours
    @param speciesName Le nom de l'espèce de l'arbre
    @param isPaused Vrai si le minuteur est en pause. Faux sinon
}
procedure renderStatsArea(phase: TPhaseSession; session: LongInt; speciesName: String; isPaused: Boolean);

const
    BORDER_CHAR = '*'; //< Caractère avec lequel le cadre est tracé
    BORDER_TREE_VERTICAL = 80; //< Colonne de la ligne qui sépare l'arbre (à gauche) du panneau à droite 
    BORDER_CLOCK_HORIZONTAL = 13; //< Ligne qui sépare l'horloge des informations de la session
    BORDER_STATS_HORIZONTAL = 20; //< Ligne qui sépare les informations de la session des instructions 
    LOGO_WIDTH = 77; //< Largeur du logo Rootine
    LOGO_X = (BORDER_WIDTH - LOGO_WIDTH) div 2; //< Colonne du coin supérieur gauche du logo 
    LOGO_Y = 5; //< Ligne du coin supérieur gauche du logo 
    HEADING_ROW = 16; //< Ligne du titre centré, sous le logo
    CONTENT_ROW = 18; //< Première ligne du contenu d'un écran, sous le titre 
    MENU_X = 40; //< Colonne de gauche des menus et des choix 
    LIST_X = 30; //< Colonne de gauche des listes, de la connexion et du profil 
    FORM_X = 15; //< Colonne de gauche du formulaire d'inscription 
    DEFAULT_COLOR = crt.White; //< Couleur par défaut du programme 
    LEFT_ARROW = #77; //< Code de la touche flèche gauche
    RIGHT_ARROW = #75; //< Code de la touche flèche droite
    KEY_ENTER = #13; //< Code de la touche Entrée
    KEY_ESC = #27; //< Code de la touche Échap

implementation

function phaseLabel(phase: TPhaseSession): String;
begin
    { returns the French label of a session phase }
    if phase = FOCUS then
        phaseLabel := 'Concentration'
    else if phase = SHORT_BREAK then
        phaseLabel := 'Pause courte'
    else if phase = LONG_BREAK then
        phaseLabel := 'Pause longue'
    else
        phaseLabel := '';
end;

procedure renderOuterBorder();
var 
    width, height : LongInt;
begin 
    GoToXY(1, 1);
    for height := 1 to BORDER_HEIGHT do
    begin
        if (height = 1) or (height = BORDER_HEIGHT) then
        begin 
            for width := 1 to BORDER_WIDTH do
                write(BORDER_CHAR);
        end
        else 
        begin 
            GoToXY(1, height);
            write(BORDER_CHAR);
            GoToXY(BORDER_WIDTH, height);
            write(BORDER_CHAR);

            if (height = BORDER_HEIGHT - 1) then
                writeln;
        end;
    end;
end;

procedure renderVerticalSeparator();
var
    vertical : LongInt;
begin
    { draws the vertical line between the tree (left) and the right-hand panel }
    for vertical := 2 to BORDER_HEIGHT - 1 do
    begin
        GoToXY(BORDER_TREE_VERTICAL, vertical);
        write(BORDER_CHAR);
    end;
end;

procedure renderHorizontalSeparator(y: LongInt);
var
    horizontal : LongInt;
begin
    { draws a horizontal line across the right-hand panel at the specified y-coordinate }
    for horizontal := BORDER_TREE_VERTICAL + 1 to BORDER_WIDTH - 1 do
    begin
        GoToXY(horizontal, y);
        write(BORDER_CHAR);
    end;
end;

procedure renderInnerBorder();
begin
    { display the separation line between the tree and the clock/stats/instructions areas }
    renderVerticalSeparator();
    { display the separation line between the clock and the stats areas }
    renderHorizontalSeparator(BORDER_CLOCK_HORIZONTAL);
    { display the separation line between the stats and instructions areas }
    renderHorizontalSeparator(BORDER_STATS_HORIZONTAL);
end;

procedure renderScreenHeader(heading: String);
begin
    clrscr;
    RootineLogo(LOGO_X, LOGO_Y);
    renderOuterBorder();
    GoToXY((BORDER_WIDTH - length(heading)) div 2, HEADING_ROW);
    write(heading);
end;

procedure initialiseScreen();
begin
    TextColor(DEFAULT_COLOR);
    clrscr;
    leaveArea();
end;

procedure displayStartMenu(var choice: TStartChoice);
var 
    key: Char;
begin 
    { menu }
    enterArea(MENU_X, CONTENT_ROW, MENU_X + 40, BORDER_HEIGHT - 2);

    writeln('Bienvenue ! Veuillez choisir une option :');
    writeln;
    writeln('[1]   Importer un compte existant');
    writeln;
    writeln('[2]   Creer un nouveau compte');
    writeln;
    writeln('[0]   Quitter');

    leaveArea();

    { user's input }
    choice := NONE_START;
    repeat
        key := readkey;

        if (key = '1') then
            choice := IMPORT
        else if (key = '2') then
            choice := REGISTER
        else if (key = '0') then
            choice := QUIT_START;
    until choice in [IMPORT, REGISTER, QUIT_START];
end;

procedure displayMainMenu(var choice: TMainMenuChoice; user: TUser);
const
    MSG_WIDTH = length('[1]   Demarrer une session de travail');
var 
    welcomeMessage: String;
    key: Char;
begin 
    { if the user has a first name, use it in the welcome message. 
        otherwise, use the username }
    if getName(user) = '' then
        welcomeMessage := 'Salut, ' + getUsername(user) + ' ! Pret a commencer une session de travail ?'
    else
        welcomeMessage := 'Salut, ' + getName(user) + ' ! Pret a commencer une session de travail ?';

    { center the welcome message horizontally }
    GoToXY((BORDER_WIDTH - length(welcomeMessage)) div 2, HEADING_ROW);
    writeln(welcomeMessage);
    writeln;

    { center the options area horizontally }
    enterArea((BORDER_WIDTH - MSG_WIDTH) div 2 + 1, CONTENT_ROW, BORDER_WIDTH - 2, BORDER_HEIGHT - 2);

    { menu }
    writeln('Veuillez choisir une option :');
    writeln;
    writeln('[1]   Demarrer une session de travail');
    writeln;
    writeln('[2]   Voir mon profil');
    writeln;
    writeln('[3]   Voir ma foret');
    writeln;
    writeln('[4]   Se deconnecter');
    writeln;
    writeln('[0]   Quitter');

    leaveArea();

    { user's input }
    choice := NONE_MAINMENU;
    repeat
        key := readkey;

        if (key = '1') then
            choice := START
        else if (key = '2') then
            choice := VIEW_PROFILE
        else if (key = '3') then
            choice := VIEW_FOREST
        else if (key = '4') then
            choice := LOGOUT
        else if (key = '0') then
            choice := QUIT_MAINMENU;
    until choice in [VIEW_PROFILE, VIEW_FOREST, LOGOUT, START, QUIT_MAINMENU];
end;

procedure displayLogin(var username: String);
const
    MSG_WIDTH = length('Veuillez entrer votre nom d''utilisateur : ');
begin 
    enterArea((BORDER_WIDTH - MSG_WIDTH) div 3, CONTENT_ROW, BORDER_WIDTH - 2, BORDER_HEIGHT - 2);

    { enter username. if doesn't exist, ask again. }
    repeat
        GoToXY(1, 1);
        clreol;
        write('Veuillez entrer votre nom d''utilisateur : ');
        readln(username);
        username := lowercase(username);

        if not userExists(username) and (username <> '') then
        begin
            GoToXY(1, 2);
            clreol;
            writeln('Utilisateur inexistant. Veuillez reessayer.');
        end;
    until userExists(username) or (username = '');

    leaveArea();
end;

procedure displayRegister(var firstname, username, description: String);
begin 
    { initialise variables }
    firstname := '';
    username := '';
    description := '';

    enterArea(FORM_X, CONTENT_ROW, FORM_X + 90, BORDER_HEIGHT - 2);

    { display instructions; 91 is the width of the window, so the lines are cut between words }
    writeln('Attention ! ');
    writeWrapped('- Les espaces et les caracteres speciaux ne sont pas autorises dans le nom d''utilisateur.', 91);
    writeWrapped('- Le nom d''utilisateur doit etre unique et entre 1 et 15 caracteres.', 91);
    writeWrapped('- Les caracteres speciaux, sauf le tiret et l''apostrophe, ne sont pas autorises dans le prenom.', 91);

    { enter username. if already exists or invalid, ask again. an empty username cancels. }
    repeat
        GoToXY(1, 7);
        clreol;
        write('Veuillez entrer votre nom d''utilisateur : ');
        readln(username);
        username := lowercase(username);

        { remove the previous error message, then display the new one if needed }
        GoToXY(1, 8);
        clreol;
        if (username <> '') and userExists(username) then
            writeln('Nom d''utilisateur deja existant. Veuillez reessayer.')
        else if (username <> '') and not isValidUsername(username) then
            writeln('Nom d''utilisateur invalide. Veuillez reessayer.');
    until (username = '') or ((not userExists(username)) and isValidUsername(username));

    { firstname and desc are only asked if the registration was not cancelled }
    if username <> '' then
    begin
        { enter first name, if invalid, ask again }
        repeat
            GoToXY(1, 9);
            clreol;
            write('Veuillez entrer votre prenom : ');
            readln(firstname);

            { remove the previous error message, then display the new one if needed }
            GoToXY(1, 10);
            clreol;
            if not isValidName(firstname) then
                writeln('Prenom invalide. Veuillez reessayer.');
        until isValidName(firstname);

        GoToXY(1, 11);
        clreol;
        write('Veuillez entrer une description de votre profil : ');
        readln(description);
    end;

    leaveArea();
end;

procedure displayProfile(user: TUser);
const
    BOX_WIDTH = 40; { width of the box, borders included }
    STATS_WIDTH = 54; { width of the statistics area, borders included } 
    GAP_WIDTH = 6; { width of the gap between the box and the statistics area }
    BOX_X = (BORDER_WIDTH - 2 - BOX_WIDTH - STATS_WIDTH - GAP_WIDTH) div 2; { starting column of the box }
    STATS_X = BOX_X + BOX_WIDTH + GAP_WIDTH; { starting column of the statistics area }
    MSG_WIDTH = length('Appuyez sur une touche pour revenir...'); { width of the message at the bottom }
var
    i, totalTrees: LongInt;
    joinDate: TDate;
    forest: TForest;
    nickname, description: String;
begin
    { get date and the forest of the user }
    joinDate := getJoinDate(user);
    forest := getForest(user);

    { calculate the total number of trees grown }
    totalTrees := 0;
    for i := 1 to getNbSpecies(forest) do
        totalTrees := totalTrees + getNbTreesGrown(forest, i);

    { we make the nickname uppercase and make it feel bigger by adding space between the letters }
    nickname := uppercase(getUsername(user));
    if length(nickname) * 2 - 1 <= 19 then
        for i := length(nickname) - 1 downto 1 do
            insert(' ', nickname, i + 1)
    else
        nickname := copy(nickname, 1, 19);  { we cut the nickname if it's too long }

    description := getUserDescription(user);

    { enter the area where the box will be drawn }
    enterArea(BOX_X, CONTENT_ROW + 1, BORDER_WIDTH - 1, CONTENT_ROW + 13);

    { box frame }
    write('+', StringOfChar('-', BOX_WIDTH - 2), '+');
    GoToXY(1, 12);
    write('+', StringOfChar('-', BOX_WIDTH - 2), '+');
    for i := 2 to 11 do
    begin
        GoToXY(1, i);
        write('|');
        GoToXY(BOX_WIDTH, i);
        write('|');
    end;

    GoToXY(3, 3);
    write('+', StringOfChar('-', 12), '+');
    GoToXY(3, 12);
    write('+', StringOfChar('-', 12), '+');
    for i := 4 to 11 do
    begin
        GoToXY(3, i);
        write('|');
        GoToXY(16, i);
        write('|');
    end;

    { little portrait }
    GoToXY(4, 5);
    write('    .--.    ');
    GoToXY(4, 6);
    write('   (    )   ');
    GoToXY(4, 7);
    write('    ''--''    ');
    GoToXY(4, 8);
    write('  .------.  ');
    GoToXY(4, 9);
    write(' /        \ ');

    { writing the information }
    GoToXY(20, 5);
    TextColor(crt.Yellow);
    write(nickname);
    TextColor(DEFAULT_COLOR);
    GoToXY(20, 7);
    write(getName(user));
    GoToXY(20, 8);
    write(format('%.2d/%.2d/%4d', [getDay(joinDate), getMonth(joinDate), getYear(joinDate)]));
    GoToXY(20, 10);
    write(copy(description, 1, 19)); { we only display the first 19 characters of the description on the first line, the rest is cut off and shown on the second line }
    GoToXY(20, 11);
    write(copy(description, 20, 19));

    leaveArea();

    { statistics }
    enterArea(STATS_X, CONTENT_ROW + 4, BORDER_WIDTH - 1, CONTENT_ROW + 9);

    GoToXY(1, 2);
    write('Nombre de cycles completes : ', getNbCyclesDone(user));
    GoToXY(1, 3);
    write('Nombre de sessions completees : ', getNbSessionsDone(user));
    GoToXY(1, 4);
    write('Temps total de concentration : ', format('%.2d:%.2d:%.2d', [getTotalFocusTime(user) div 3600, getTotalFocusTime(user) div 60 mod 60, getTotalFocusTime(user) mod 60]));
    GoToXY(1, 5);
    write('Nombre d''especes differentes ayant pousse : ', getNbSpecies(forest));
    GoToXY(1, 6);
    write('Nombre total d''arbres ayant pousse : ', totalTrees);

    leaveArea();

    GoToXY((BORDER_WIDTH - 2 - MSG_WIDTH) div 2 + 1, 16); { center the message horizontally }
    write('Appuyez sur une touche pour revenir...');

    leaveArea();
end; 

procedure displayForestOverview(forest: TForest; var idx: LongInt);
const
    ROWS_PER_COLUMN = 7; { divides the list into multiple columns }
    COLUMN_WIDTH = 30;
var
    i, nbSpecies: LongInt;
    heading: String;
begin
    { get information about nbspecies }
    nbSpecies := getNbSpecies(forest);

    if nbSpecies = 0 then
        heading := 'Votre foret est vide pour le moment.'
    else
        heading := 'Votre foret : choisissez une espece a afficher :';

    renderScreenHeader(heading);

    if nbSpecies = 0 then
    begin
        enterArea(2, CONTENT_ROW, BORDER_WIDTH - 1, BORDER_HEIGHT - 2);

        GoToXY((BORDER_WIDTH - 2 - length('Terminez une session de concentration pour faire pousser votre premier arbre.')) div 2 + 1, 1);
        write('Terminez une session de concentration pour faire pousser votre premier arbre.');

        GoToXY((BORDER_WIDTH - 2 - length('Appuyez sur une touche pour revenir...')) div 2 + 1, 3);
        write('Appuyez sur une touche pour revenir...');

        leaveArea();
        readkey;
        idx := 0;
    end
    else
    begin
        { species are listed in columns of ROWS_PER_COLUMN entries, with their tree count }
        { the list is centered according to its number of columns }
        enterArea((BORDER_WIDTH - ((nbSpecies - 1) div ROWS_PER_COLUMN + 1) * COLUMN_WIDTH) div 2 + 2, CONTENT_ROW, BORDER_WIDTH - 1, BORDER_HEIGHT - 2);

        for i := 1 to nbSpecies do
        begin
            { formula to calculate position to print items in this layout }
            GoToXY(1 + ((i - 1) div ROWS_PER_COLUMN) * COLUMN_WIDTH, 1 + ((i - 1) mod ROWS_PER_COLUMN)); 

            { %-6s: pads the number into 6 characters }
            write(format('%-6s%s (x%d)', ['[' + inttostr(i) + ']', getForestSpeciesName(forest, i), getNbTreesGrown(forest, i)]));
        end;
        GoToXY(1, ROWS_PER_COLUMN + 2);
        write('[0]   Retour');
        GoToXY(1, ROWS_PER_COLUMN + 4);
        idx := readInteger('Votre choix : ', 0, nbSpecies);

        leaveArea();
    end;
end;

procedure displayTreeFull(tree: TTree; deadline: Int64; var timedOut: Boolean);
var
    key: Char;
begin
    { render borders }
    clrscr;
    renderOuterBorder();
    renderVerticalSeparator();

    { render the tree in final phase }
    renderTreeArea(tree, getNbPhases(tree));

    enterArea(BORDER_TREE_VERTICAL + 3, 3, BORDER_WIDTH - 4, BORDER_HEIGHT - 1);

    { info in the right }
    writeln(uppercase(getSpeciesName(tree)));
    writeln('Apercu de l''etat final');
    writeln;
    writeWrapped(getTreeDescription(tree), BORDER_WIDTH - 4 - (BORDER_TREE_VERTICAL + 3) + 1);
    writeln;
    writeln;
    writeln('Appuyez sur une touche pour revenir');
    timedOut := not waitKeyUntil(deadline, BORDER_HEIGHT - 6, key);

    leaveArea();
end;

procedure displayCycleModeMenu(var mode: TMode);
var
    key: Char;
    isReturn: Boolean;
    heading: String;
begin
    { initialise variables }
    isReturn := False;
    mode := NONE_MODE;
    heading := 'Veuillez choisir un mode de cycle :';

    renderScreenHeader(heading);

    enterArea((BORDER_WIDTH - length('[2]   Mode Personnalise')) div 2 + 1, CONTENT_ROW, BORDER_WIDTH - 2, BORDER_HEIGHT - 2);

    writeln('[1]   Mode Pomodoro');
    writeln;
    writeln('[2]   Mode Personnalise');
    writeln;
    writeln('[0]   Retour');

    leaveArea();

    repeat
        key := readkey;

        if (key = '1') then
            mode := POMODORO
        else if (key = '2') then
            mode := CUSTOM
        else if (key = '0') then
            isReturn := True;
    until (mode in [POMODORO, CUSTOM]) or isReturn;
end;

{ durations are given in seconds }
procedure printConfiguration(focus, shortBreak, longBreak, nbSessions: LongInt);
begin
    writeln('Duree de concentration : ', focus div 60, ' m ', focus mod 60, ' s');
    writeln;
    writeln('Duree de pause courte : ', shortBreak div 60, ' m ', shortBreak mod 60, ' s');
    writeln;
    writeln('Duree de pause longue : ', longBreak div 60, ' m ', longBreak mod 60, ' s');
    writeln;
    writeln('Sessions avant une pause longue : ', nbSessions);
end;

function readDuration(title: String; maxMinutes: LongInt): LongInt;
const
    SECONDS_COLUMN = 21;
var
    minutes, seconds, row: LongInt;
begin
    row := WhereY;
    write(title, ' (max ', maxMinutes, ' minutes)');
    repeat
        { both labels are shown at once, the cursor then goes to the minutes and to the seconds }
        GoToXY(1, row + 1);
        write('minutes : ');
        GoToXY(SECONDS_COLUMN, row + 1);
        write('secondes : ');

        GoToXY(1, row + 1);
        minutes := readIntegerAt('minutes : ', 0, maxMinutes, 1);

        GoToXY(SECONDS_COLUMN, row + 1);
        { the maximum is exactly maxMinutes minutes, so the seconds are not asked and set to 0 }
        if minutes = maxMinutes then
        begin
            seconds := 0;
            write('secondes : 0');
        end
        else
            seconds := readIntegerAt('secondes : ', 0, 59, SECONDS_COLUMN);

        if (minutes = 0) and (seconds = 0) then
        begin
            GoToXY(1, row + 2);
            clreol;
            write('Duree invalide : elle doit etre d''au moins 1 seconde.');
        end;
    until (minutes > 0) or (seconds > 0);

    readDuration := minutes * 60 + seconds;
end;

procedure displayCustomConfiguration(var focusDuration, shortBreakDuration, longBreakDuration, nbSessionsBeforeLongBreak: LongInt; var confirmed: Boolean);
const
    MAX_MINUTES = 90;
    MAX_NB_SESSIONS = 99;
var
    key: Char;
    heading: String;
begin
    repeat
        { form: each duration uses 3 rows (title, minutes and seconds, error message) followed by an empty row }
        heading := 'Mode personnalise : entrez vos parametres';
        renderScreenHeader(heading);

        enterArea((BORDER_WIDTH - length('Sessions avant une pause longue (1-99) : ')) div 2 + 1, CONTENT_ROW, BORDER_WIDTH - 2, BORDER_HEIGHT - 2);

        GoToXY(1, 1);
        focusDuration := readDuration('Duree de concentration', MAX_MINUTES);
        GoToXY(1, 5);
        shortBreakDuration := readDuration('Duree de pause courte', MAX_MINUTES);
        GoToXY(1, 9);
        longBreakDuration := readDuration('Duree de pause longue', MAX_MINUTES);
        GoToXY(1, 13);
        nbSessionsBeforeLongBreak := readInteger(format('Sessions avant une pause longue (1-%d) : ', [MAX_NB_SESSIONS]), 1, MAX_NB_SESSIONS);

        leaveArea();

        { summary and choice }
        heading := 'Votre configuration :';
        renderScreenHeader(heading);

        enterArea((BORDER_WIDTH - length('Sessions avant une pause longue : 99')) div 2 + 1, CONTENT_ROW, BORDER_WIDTH - 2, BORDER_HEIGHT - 2);

        printConfiguration(focusDuration, shortBreakDuration, longBreakDuration, nbSessionsBeforeLongBreak);
        writeln;
        writeln('[1]   Confirmer et demarrer');
        writeln;
        writeln('[2]   Modifier les parametres');
        writeln;
        writeln('[0]   Annuler');

        leaveArea();

        repeat
            key := readkey;
        until (key = '1') or (key = '2') or (key = '0');
    until key <> '2';

    confirmed := (key = '1');
end;

procedure displayPomodoroConfiguration(focusDuration, shortBreakDuration, longBreakDuration, nbSessionsBeforeLongBreak: LongInt; var confirmed: Boolean);
var
    key: Char;
    heading: String;
begin
    heading := 'Mode Pomodoro';
    renderScreenHeader(heading);

    enterArea((BORDER_WIDTH - length('Sessions avant une pause longue : 99')) div 2 + 1, CONTENT_ROW, BORDER_WIDTH - 2, BORDER_HEIGHT - 2);

    { the durations of the pomodoro are in minutes }
    printConfiguration(focusDuration * 60, shortBreakDuration * 60, longBreakDuration * 60, nbSessionsBeforeLongBreak);
    writeln;
    writeln('[1]   Confirmer et demarrer');
    writeln;
    writeln('[0]   Annuler');

    leaveArea();

    repeat
        key := readkey;
    until (key = '1') or (key = '0');

    confirmed := (key = '1');
end;

procedure displayTreeList(species: TStringArray; var choice: LongInt; deadline: Int64; var timedOut: Boolean);
const
    NAME_ROW = 1; { rows are relative to CONTENT_ROW }
    HELP_ROW = 3;
    COUNTDOWN_ROW = 14;
var
    i, nbSpecies, x: LongInt;
    heading, line, help: String;
    key, code: Char;
    done: Boolean;
begin
    nbSpecies := getNbAvailableSpecies(species);
    heading := 'Selectionnez un arbre a faire pousser :';
    help := '[<-][->] Defiler   [Entree] Choisir   [Echap] Retour';

    renderScreenHeader(heading);

    { the area is as wide as the text and centered in the frame }
    x := (BORDER_WIDTH - length(help)) div 2 + 1;
    enterArea(x, CONTENT_ROW + HELP_ROW - 1, x + length(help) - 1, CONTENT_ROW + HELP_ROW - 1);
    write(help);
    leaveArea();

    i := 0; { index in species, starts at 0 }
    done := False;
    timedOut := False;
    choice := 0;

    repeat
        { display the current species in the center, between arrows }
        line := '<   ' + species[i] + '   >';

        { the row is erased first, so that a shorter name does not leave characters of the previous one }
        enterArea(2, CONTENT_ROW + NAME_ROW - 1, BORDER_WIDTH - 1, CONTENT_ROW + NAME_ROW - 1);
        clreol;
        leaveArea();
        
        x := (BORDER_WIDTH - length(line)) div 2 + 1;
        enterArea(x, CONTENT_ROW + NAME_ROW - 1, x + length(line) - 1, CONTENT_ROW + NAME_ROW - 1);
        write(line);
        leaveArea();

        { same area and same row as the countdown of displayTreeChoice, so it is at the same position }
        enterArea((BORDER_WIDTH - length('[0]   Retour / Choisir un autre arbre')) div 2 + 1, CONTENT_ROW, BORDER_WIDTH - 2, BORDER_HEIGHT - 2);

        if not waitKeyCodeUntil(deadline, COUNTDOWN_ROW, key, code) then
            timedOut := True { time is up }
        else if key = KEY_SPECIAL then
        begin
            if code = RIGHT_ARROW then
                i := (i + 1) mod nbSpecies
            else if code = LEFT_ARROW then
                i := (i - 1 + nbSpecies) mod nbSpecies;
        end
        else if key = KEY_ENTER then
        begin
            choice := i + 1; { the caller expects a number from 1 to nbSpecies }
            done := True;
        end
        else if key = KEY_ESC then
            done := True; { choice stays 0 = return }
        leaveArea();
    until done or timedOut;
end;

procedure displayTreeChoice(speciesName: String; var action: TTreeChoice; deadline: Int64; var timedOut: Boolean);
var
    key: Char;
    heading: String;
begin
    { initialise variables }
    heading := 'Vous avez choisi : ' + speciesName;
    action := NONE_TREECHOICE;
    timedOut := False;

    renderScreenHeader(heading);

    enterArea((BORDER_WIDTH - length('[0]   Retour / Choisir un autre arbre')) div 2 + 1, CONTENT_ROW, BORDER_WIDTH - 2, BORDER_HEIGHT - 2);

    writeln('[1]   Confirmer ce choix');
    writeln;
    writeln('[2]   Voir un apercu de l''arbre');
    writeln;
    writeln('[0]   Retour / Choisir un autre arbre');

    repeat
        if waitKeyUntil(deadline, 14, key) then
        begin
            if (key = '1') then
                action := CONFIRM_TREE
            else if (key = '2') then
                action := PREVIEW_TREE
            else if (key = '0') then
                action := CANCEL_TREE;
        end
        else
        begin
            timedOut := True;
            action := CANCEL_TREE;
        end;
    until action <> NONE_TREECHOICE;

    leaveArea();
end;

procedure renderTreeArea(tree: TTree; treePhase: LongInt);
var 
    vertical, horizontal: LongInt;
    phase: TPhase;
begin 
    phase := getPhase(tree, treePhase);

    for vertical := 2 to MAX_VERTICAL - 1 do
    begin
        for horizontal := 2 to MAX_HORIZONTAL - 1 do
        begin
            GoToXY(horizontal, vertical);
            TextColor(Byte(TColor(getColor(phase, horizontal, vertical))));
            write(getElement(phase, horizontal, vertical));
        end;
        writeln;
    end;

    TextColor(DEFAULT_COLOR);
    GoToXY(1, 1);
end;

procedure renderDigit(offsetX, digit: LongInt);
begin
    { draws one clock symbol (digit 0..9, or -1 for the colon) at a horizontal offset inside the clock area }
    enterArea(BORDER_TREE_VERTICAL + offsetX, 4, BORDER_WIDTH - 1, BORDER_CLOCK_HORIZONTAL);
    displayClockNumber(digit);
    leaveArea();
end;

procedure renderClockArea(time: LongInt);
var
    m1, m2, s1, s2: LongInt;
begin
    { calculate each component of the clock }
    m1 := (time div 60) div 10;
    m2 := (time div 60) mod 10;
    s1 := (time - (time div 60) * 60) div 10;
    s2 := (time - (time div 60) * 60) mod 10;

    renderDigit(4, m1);
    renderDigit(12, m2);
    renderDigit(19, -1); { colon }
    renderDigit(24, s1);
    renderDigit(32, s2);
end;

procedure renderInstructionsArea(sessionPhase: TPhaseSession);
begin 
    enterArea(BORDER_TREE_VERTICAL + 3, BORDER_STATS_HORIZONTAL + 2, BORDER_WIDTH - 1, BORDER_HEIGHT - 1);
    clrscr;

    if sessionPhase = FOCUS then
    begin 
        writeln('[1] Pause/Resume');
        writeln;
        writeln('[0] Quitter la session');
    end
    else
    begin 
        writeln('[1] Pause/Resume');
        writeln;
        writeln('[2] Passer a la prochaine session');
        writeln;
        writeln('[3] Changer d''arbre');
        writeln;
        writeln('[0] Quitter la session');
    end;

    leaveArea();
end;

procedure renderStatsArea(phase: TPhaseSession; session: LongInt; speciesName: String; isPaused: Boolean);
begin
    enterArea(BORDER_TREE_VERTICAL + 3, BORDER_CLOCK_HORIZONTAL + 2, BORDER_WIDTH - 1, BORDER_STATS_HORIZONTAL - 1);
    clrscr;

    writeln('Phase : ', phaseLabel(phase));
    writeln('Session : ', session);
    writeln('Arbre : ', speciesName);

    { write, not writeln: a newline on the last row would scroll the area }
    if isPaused then
        write('Etat : En pause')
    else
        write('Etat : En cours');

    leaveArea();
end;

procedure pollSessionInput(sessionPhase: TPhaseSession; var action: TSessionAction);
var
    key: Char;
begin
    action := NONE_SESSIONACTION;

    if keypressed then
    begin
        key := readkey;

        if key = KEY_SPECIAL then
            readkey { special keys send a second code that must be skipped }
        else if key = '1' then
            action := TOGGLE_PAUSE
        else if key = '0' then
            action := QUIT_SESSION
        else if (sessionPhase <> FOCUS) and (key = '2') then
            action := SKIP_PHASE
        else if (sessionPhase <> FOCUS) and (key = '3') then
            action := CHANGE_TREE;
    end;
end;

procedure displayCycleEnd(cycle: TCycle);
var
    heading, modeName: String;
    nbSessionsDone: LongInt;
begin
    { a cycle can only succeed from a break (the current session is complete) 
    and only be abandoned during a focus phase (the current session is unfinished) }

    if getState(cycle) = FINISHED then
    begin
        heading := 'Cycle termine, bravo !';
        nbSessionsDone := getCurrentSession(cycle);
    end
    else
    begin
        heading := 'Cycle abandonne : l''arbre en cours n''a pas survecu.';
        nbSessionsDone := getCurrentSession(cycle) - 1;
    end;

    if getMode(cycle) = POMODORO then
        modeName := 'Pomodoro'
    else
        modeName := 'Personnalise';

    renderScreenHeader(heading);

    enterArea(MENU_X, CONTENT_ROW, MENU_X + 40, BORDER_HEIGHT - 2);

    writeln('Mode : ', modeName);
    writeln;
    writeln('Sessions de concentration terminees : ', nbSessionsDone);
    writeln;
    write('Appuyez sur une touche pour continuer...');

    leaveArea();
    readkey;
end;

procedure displayQuitConfirmation();
begin
    enterArea(BORDER_TREE_VERTICAL + 3, BORDER_STATS_HORIZONTAL + 2, BORDER_WIDTH - 1, BORDER_HEIGHT - 1);
    clrscr;

    writeln('Quitter la session ?');
    writeln;
    writeln('L''arbre en cours va mourir.');
    writeln;
    writeln('[1] Oui, quitter');
    writeln;
    writeln('[2] Non, continuer');

    leaveArea();
end;

procedure pollQuitConfirmation(var answer: TQuitAnswer);
var
    key: Char;
begin
    { reads the answer to the quit confirmation without waiting: QUIT_PENDING if no valid key was pressed }
    answer := QUIT_PENDING;

    if keypressed then
    begin
        key := readkey;

        if key = KEY_SPECIAL then
            readkey { special keys send a second code that must be skipped }
        else if key = '1' then
            answer := QUIT_YES
        else if key = '2' then
            answer := QUIT_NO;
    end;
end;

procedure displayLogout();
const 
    MSG = 'Appuyez sur une touche pour continuer...';
begin
    renderScreenHeader('Vous avez ete deconnecte avec succes. A bientot !');
    GoToXY((BORDER_WIDTH - length(MSG)) div 2, CONTENT_ROW + 1);
    write(MSG);
    readkey;
end;

procedure displayQuit();
const 
    MSG = 'Appuyez sur une touche pour quitter...';
begin
    renderScreenHeader('Le programme se termine. Merci d''avoir utilise Rootine !');
    GoToXY((BORDER_WIDTH - length(MSG)) div 2, CONTENT_ROW + 1);
    write(MSG);
    readkey;
end;

end.

