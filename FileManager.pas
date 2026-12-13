{ 
    Cette unité gère la lecture et l'écriture des fichiers de sauvegarde des profils et des arbres.
}
unit FileManager;

interface

uses UserData, TreeData, SysUtils;

const
    PATH_DATA = 'data/'; //< Chemin vers le dossier contenant les données.
    PATH_USER = 'data/users/'; //< Chemin vers le dossier contenant les fichiers de sauvegarde des profils.
    PATH_TREE = 'data/trees/'; //< Chemin vers le dossier contenant les fichiers de sauvegarde des arbres.
    FILE_EXT_USER = '.user'; //< Extension des fichiers de sauvegarde des profils.
    FILE_EXT_TREE = '.dat'; //< Extension des fichiers de sauvegarde des arbres.
    
{   
    @abstract(Vérifie si un profil existe)
    Elle cherche un fichier nommé @code(username.user) dans le dossier @code(PATH_USER).
    @param(username Le nom d'utilisateur à vérifier.)
    @returns(Un booléen indiquant si le profil existe.)
}
function userExists(username: string): Boolean;

{   
    @abstract(Enregistre un profil dans un fichier.
    Crée/actualise @code(username.user) et remplace l'ancienne sauvegarde. Le pseudo doit être un nom de fichier valide, sans chemin.)
}
procedure saveUser(user: TUser);

{   
    @abstract(Charge un profil depuis son fichier)
    Le pseudo doit être un nom de fichier valide, sans chemin. Retourne un @code(TUser) vide si le profil n'existe pas.
    @param(username Le nom d'utilisateur à charger.)
    @returns(Un @code(TUser) actualisé.)
}
function loadUser(username: string): TUser;


{   
    @abstract(Vérifie si une espèce d'arbre existe)
    Elle cherche un fichier nommé @code(speciesName.dat) dans le dossier @code(PATH_TREE).
    @param(speciesName Le nom de l'espèce à vérifier.)
    @returns(Un booléen indiquant si l'espèce existe.)
}
function treeExists(speciesName: string): Boolean;

{   
    @abstract(Charge une espèce d'arbre depuis son fichier)
    Le nom de l'espèce doit être un nom de fichier valide, sans chemin. Retourne un @code(TTree) vide si l'espèce n'existe pas.
    @param(speciesName Le nom de l'espèce à charger.)
    @returns(Un @code(TTree) actualisé.)
}
function loadTree(speciesName: string): TTree;

{ 
    @abstract(Récupère la liste des espèces d'arbres disponibles)
    Parcourt le dossier @code(PATH_TREE) et retient chaque fichier d'extension @code(FILE_EXT_TREE), en ignorant les dossiers et les fichiers cachés. Le nom d'une espèce est celui du fichier, sans son extension. @br
    Les noms sont triés par ordre alphabétique.
    @returns(Un @code(TStringArray) contenant les noms des espèces d'arbres disponibles, ou un tableau vide si le dossier ne contient aucune espèce.)
}
function getAvailableSpecies(): TStringArray;

{ 
    @abstract(Compte les espèces présentes dans la liste)
    @returns(Un entier représentant le nombre d'espèces présentes dans la liste.)
}
function getNbAvailableSpecies(availableSpecies: TStringArray): LongInt;

implementation

procedure createDataFolders();
begin
    { creates the data folders (users and trees) if they are missing }
    ForceDirectories(PATH_USER);
    ForceDirectories(PATH_TREE);
end;

function userExists(username: string): Boolean;
begin
    userExists := FileExists(PATH_USER + username + FILE_EXT_USER);
end;

procedure saveUser(user: TUser);
var
    f: File of TUser;
begin
    createDataFolders();
    assign(f, PATH_USER + getUsername(user) + FILE_EXT_USER);
    rewrite(f);
    write(f, user);
    close(f);
end;

function loadUser(username: String): TUser;
var
    f: File of TUser;
    user: TUser;
begin
    user := initialiseUser();

    if userExists(username) then
    begin
        assign(f, PATH_USER + username + FILE_EXT_USER);
        reset(f);
        read(f, user);
        close(f);
    end;
    
    loadUser := user;
end;

function treeExists(speciesName: string): Boolean;
begin
    treeExists := FileExists(PATH_TREE + speciesName + FILE_EXT_TREE);
end;

function loadTree(speciesName: string): TTree;
var
    f: File of TTree;
    tree: TTree;
begin

    if treeExists(speciesName) then
    begin
        assign(f, PATH_TREE + speciesName + FILE_EXT_TREE);
        reset(f);
        read(f, tree);
        close(f);
    end
    else
    begin
        tree := initialiseTree();
    end;
    loadTree := tree;
end;

function getAvailableSpecies(): TStringArray;
var
    treename, tmp: String;
    sr: TSearchRec;
    tab: TStringArray;
    i, j: LongInt;
begin
    setLength(tab, 0);

    { read tree file names, skipping folders and hidden files }
    if FindFirst(PATH_TREE + '*' + FILE_EXT_TREE, faAnyFile, sr) = 0 then
    begin
        repeat
            if ((sr.Attr and faDirectory) = 0) and (sr.name[1] <> '.') then
            begin
                treename := ChangeFileExt(sr.name, ''); // remove the extension
                setLength(tab, Length(tab) + 1);
                tab[Length(tab) - 1] := treename;
            end;
        until FindNext(sr) <> 0;
        FindClose(sr);

        { sort the array alphabetically using exchange sort (O(n^2)) }
        for i := 0 to Length(tab) - 2 do
        begin
            for j := i + 1 to Length(tab) - 1 do
                if tab[i] > tab[j] then
                begin
                    tmp := tab[i];
                    tab[i] := tab[j];
                    tab[j] := tmp;
                end;
        end;
    end;
    getAvailableSpecies := tab;
end;

function getNbAvailableSpecies(availableSpecies: TStringArray): LongInt;
begin
    getNbAvailableSpecies := length(availableSpecies);
end;

end.
