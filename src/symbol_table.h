#ifndef SYMBOL_TABLE_H
#define SYMBOL_TABLE_H

typedef enum {
    T_INCONNU = 0,
    T_ENTIER,
    T_REEL,
    T_CHAINE,
    T_BOOLEEN
} TypeVar;

typedef struct {
    char nom[64];
    TypeVar type;
    int ligne_decl;
} Symbole;

void init_table(void);
int ajouter_symbole(const char *nom, TypeVar type, int ligne);
TypeVar chercher_type(const char *nom);
const char *nom_type(TypeVar t);
void afficher_table(void);

#endif
