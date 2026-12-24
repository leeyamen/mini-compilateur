#include <stdio.h>
#include <string.h>
#include "symbol_table.h"

#define MAX_SYMBOLES 256

static Symbole table[MAX_SYMBOLES];
static int nb_symboles = 0;

void init_table(void) {
    nb_symboles = 0;
}

const char *nom_type(TypeVar t) {
    switch (t) {
        case T_ENTIER:  return "Entier";
        case T_REEL:    return "Reel";
        case T_CHAINE:  return "Chaine";
        case T_BOOLEEN: return "Booleen";
        default:        return "Inconnu";
    }
}

int ajouter_symbole(const char *nom, TypeVar type, int ligne) {
    for (int i = 0; i < nb_symboles; i++) {
        if (strcmp(table[i].nom, nom) == 0) {
            fprintf(stderr, "Ligne %d : ERREUR SEMANTIQUE : variable '%s' deja declaree (ligne %d)\n",
                    ligne, nom, table[i].ligne_decl);
            return -1;
        }
    }
    if (nb_symboles >= MAX_SYMBOLES) {
        fprintf(stderr, "ERREUR : table des symboles pleine.\n");
        return -1;
    }
    strncpy(table[nb_symboles].nom, nom, 63);
    table[nb_symboles].nom[63] = '\0';
    table[nb_symboles].type = type;
    table[nb_symboles].ligne_decl = ligne;
    nb_symboles++;
    return 0;
}

TypeVar chercher_type(const char *nom) {
    for (int i = 0; i < nb_symboles; i++) {
        if (strcmp(table[i].nom, nom) == 0) {
            return table[i].type;
        }
    }
    return T_INCONNU;
}

void afficher_table(void) {
    printf("\n--- Table des symboles (%d variable(s)) ---\n", nb_symboles);
    for (int i = 0; i < nb_symboles; i++) {
        printf("  %-15s | %-8s | ligne %d\n",
               table[i].nom, nom_type(table[i].type), table[i].ligne_decl);
    }
}
