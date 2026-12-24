%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "parser.tab.h"

int nb_erreurs_lexicales = 0;
%}

%option noyywrap yylineno

%%
"Algorithme"    { return ALGORITHME; }
"Variables"     { return VARIABLES; }
"Debut"         { return DEBUT; }
"Fin"           { return FIN; }
"Entier"        { return TYPE_ENTIER; }
"Reel"          { return TYPE_REEL; }
"Chaine"        { return TYPE_CHAINE; }
"Booleen"       { return TYPE_BOOLEEN; }

"SinonSi"       { return SINON_SI; }
"Si"            { return SI; }
"Alors"         { return ALORS; }
"Sinon"         { return SINON; }
"FinSi"         { return FIN_SI; }
"Ecrire"        { return ECRIRE; }
"Lire"          { return LIRE; }

"ET"            { return ET; }
"OU"            { return OU; }
"NON"           { return NON; }

"<-"            { return AFFECTATION; }
">="            { return SUP_EGAL; }
"<="            { return INF_EGAL; }
"=="            { return EGAL; }
"!="            { return DIFF; }
"<>"            { return DIFF; }
">"             { return SUP; }
"<"             { return INF; }
"+"             { return PLUS; }
"-"             { return MOINS; }
"*"             { return MULT; }
"/"             { return DIV; }

"("             { return PAR_OUV; }
")"             { return PAR_FERM; }
":"             { return DEUX_POINTS; }
";"             { return POINT_VIRGULE; }
","             { return VIRGULE; }

[0-9]+"."[0-9]+         { yylval.dval = atof(yytext); return REEL; }
[0-9]+                  { yylval.ival = atoi(yytext); return ENTIER; }
\"[^"\n]*\"             { yylval.sval = strdup(yytext); return CHAINE; }
[a-zA-Z_][a-zA-Z0-9_]*  { yylval.sval = strdup(yytext); return IDENTIFIANT; }

"//".*          { /* Ignorer commentaires */ }
[ \t\r\n]+      { /* Ignorer espaces et retours a la ligne */ }

.               { nb_erreurs_lexicales++;
                  fprintf(stderr, "Ligne %d : ERREUR LEXICALE : caractere interdit '%s'\n",
                          yylineno, yytext); }
%%
