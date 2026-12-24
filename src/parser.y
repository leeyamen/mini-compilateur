%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "symbol_table.h"

int yylex(void);
void yyerror(const char *s);
extern int yylineno;
extern int nb_erreurs_lexicales;

int nb_si = 0;
int nb_erreurs_semantiques = 0;

/* Liste temporaire pour stocker les identifiants d'une declaration (ex: a, b, c : Entier;) */
static char *ids_temp[64];
static int nb_ids_temp = 0;

static void ajouter_id_temp(char *nom) {
    if (nb_ids_temp < 64) {
        ids_temp[nb_ids_temp++] = nom;
    }
}

static void vider_ids_temp(TypeVar t) {
    for (int i = 0; i < nb_ids_temp; i++) {
        if (ajouter_symbole(ids_temp[i], t, yylineno) != 0) {
            nb_erreurs_semantiques++;
        }
        free(ids_temp[i]);
    }
    nb_ids_temp = 0;
}

static int types_compatibles(TypeVar cible, TypeVar source) {
    if (cible == T_INCONNU || source == T_INCONNU) return 1;
    if (cible == source) return 1;
    if (cible == T_REEL && source == T_ENTIER) return 1;
    return 0;
}

static TypeVar type_operation(TypeVar t1, TypeVar t2) {
    if (t1 == T_INCONNU || t2 == T_INCONNU) return T_INCONNU;
    if (t1 == T_CHAINE || t2 == T_CHAINE || t1 == T_BOOLEEN || t2 == T_BOOLEEN) {
        fprintf(stderr, "Ligne %d : ERREUR SEMANTIQUE : operation arithmetique incompatible entre %s et %s\n",
                yylineno, nom_type(t1), nom_type(t2));
        nb_erreurs_semantiques++;
        return T_INCONNU;
    }
    if (t1 == T_REEL || t2 == T_REEL) return T_REEL;
    return T_ENTIER;
}
%}

%union {
    int ival;
    double dval;
    char *sval;
    int tval;
}

%token ALGORITHME VARIABLES DEBUT FIN
%token TYPE_ENTIER TYPE_REEL TYPE_CHAINE TYPE_BOOLEEN
%token SI ALORS SINON_SI SINON FIN_SI
%token ECRIRE LIRE
%token ET OU NON
%token AFFECTATION SUP_EGAL INF_EGAL EGAL DIFF SUP INF
%token PLUS MOINS MULT DIV
%token PAR_OUV PAR_FERM DEUX_POINTS POINT_VIRGULE VIRGULE
%token <ival> ENTIER
%token <dval> REEL
%token <sval> CHAINE IDENTIFIANT

%type <tval> type expr

%left OU
%left ET
%right NON
%left EGAL DIFF
%left INF INF_EGAL SUP SUP_EGAL
%left PLUS MOINS
%left MULT DIV

%%
programme:
      ALGORITHME IDENTIFIANT section_variables DEBUT liste_instructions FIN
    ;

section_variables:
      /* vide */
    | VARIABLES liste_declarations
    ;

liste_declarations:
      declaration
    | liste_declarations declaration
    ;

declaration:
      liste_ids DEUX_POINTS type POINT_VIRGULE
      {
          vider_ids_temp((TypeVar)$3);
      }
    ;

liste_ids:
      IDENTIFIANT
      {
          ajouter_id_temp($1);
      }
    | liste_ids VIRGULE IDENTIFIANT
      {
          ajouter_id_temp($3);
      }
    ;

type:
      TYPE_ENTIER  { $$ = T_ENTIER; }
    | TYPE_REEL    { $$ = T_REEL; }
    | TYPE_CHAINE  { $$ = T_CHAINE; }
    | TYPE_BOOLEEN { $$ = T_BOOLEEN; }
    ;

liste_instructions:
      /* vide */
    | liste_instructions instruction
    ;

instruction:
      affectation POINT_VIRGULE
    | ecriture POINT_VIRGULE
    | lecture POINT_VIRGULE
    | condition POINT_VIRGULE
    ;

affectation:
      IDENTIFIANT AFFECTATION expr
      {
          TypeVar t_var = chercher_type($1);
          TypeVar t_expr = (TypeVar)$3;
          if (t_var == T_INCONNU) {
              fprintf(stderr, "Ligne %d : ERREUR SEMANTIQUE : variable '%s' non declaree\n",
                      yylineno, $1);
              nb_erreurs_semantiques++;
          } else if (!types_compatibles(t_var, t_expr)) {
              fprintf(stderr, "Ligne %d : ERREUR SEMANTIQUE : type incompatible pour '%s' (attendu %s, recu %s)\n",
                      yylineno, $1, nom_type(t_var), nom_type(t_expr));
              nb_erreurs_semantiques++;
          }
          free($1);
      }
    ;

ecriture:
      ECRIRE PAR_OUV CHAINE PAR_FERM
      {
          free($3);
      }
    | ECRIRE PAR_OUV expr PAR_FERM
    ;

lecture:
      LIRE PAR_OUV IDENTIFIANT PAR_FERM
      {
          if (chercher_type($3) == T_INCONNU) {
              fprintf(stderr, "Ligne %d : ERREUR SEMANTIQUE : variable '%s' non declaree dans Lire()\n",
                      yylineno, $3);
              nb_erreurs_semantiques++;
          }
          free($3);
      }
    ;

condition:
      SI expr_logique ALORS liste_instructions suite_condition FIN_SI
      { nb_si++; }
    ;

suite_condition:
      /* vide */
    | SINON liste_instructions
    | SINON_SI expr_logique ALORS liste_instructions suite_condition
    ;

expr_logique:
      expr_logique OU expr_logique
    | expr_logique ET expr_logique
    | NON expr_logique
    | PAR_OUV expr_logique PAR_FERM
    | expr SUP_EGAL expr
    | expr INF_EGAL expr
    | expr EGAL expr
    | expr DIFF expr
    | expr SUP expr
    | expr INF expr
    ;

expr:
      expr PLUS expr   { $$ = type_operation((TypeVar)$1, (TypeVar)$3); }
    | expr MOINS expr  { $$ = type_operation((TypeVar)$1, (TypeVar)$3); }
    | expr MULT expr   { $$ = type_operation((TypeVar)$1, (TypeVar)$3); }
    | expr DIV expr    { $$ = type_operation((TypeVar)$1, (TypeVar)$3); }
    | PAR_OUV expr PAR_FERM { $$ = $2; }
    | ENTIER           { $$ = T_ENTIER; }
    | REEL             { $$ = T_REEL; }
    | CHAINE           { free($1); $$ = T_CHAINE; }
    | IDENTIFIANT
      {
          TypeVar t = chercher_type($1);
          if (t == T_INCONNU) {
              fprintf(stderr, "Ligne %d : ERREUR SEMANTIQUE : variable '%s' non declaree\n",
                      yylineno, $1);
              nb_erreurs_semantiques++;
          }
          free($1);
          $$ = t;
      }
    ;
%%

void yyerror(const char *s) {
    fprintf(stderr, "Analyse syntaxique : ECHEC\n");
    fprintf(stderr, "Ligne %d : %s\n", yylineno, s);
}

int main(void) {
    init_table();
    int res = yyparse();

    if (nb_erreurs_lexicales > 0) {
        fprintf(stderr, "Analyse lexicale : ECHEC (%d erreur(s))\n", nb_erreurs_lexicales);
        return 1;
    }
    if (res != 0) {
        return 1;
    }
    if (nb_erreurs_semantiques > 0) {
        fprintf(stderr, "Analyse lexicale : OK\n");
        fprintf(stderr, "Analyse syntaxique : OK\n");
        fprintf(stderr, "Analyse semantique : ECHEC (%d erreur(s))\n", nb_erreurs_semantiques);
        return 1;
    }

    printf("Analyse lexicale : OK\n");
    printf("Analyse syntaxique : OK\n");
    printf("Analyse semantique : OK\n");
    printf("Nombre de structures Si reconnues : %d\n", nb_si);
    afficher_table();
    return 0;
}
