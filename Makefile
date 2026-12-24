CC = gcc
LEX = flex
YACC = bison
CFLAGS = -Wall -Wextra

all: compilateur

compilateur: src/lex.yy.c src/parser.tab.c src/symbol_table.c src/symbol_table.h
	$(CC) $(CFLAGS) -o compilateur src/lex.yy.c src/parser.tab.c src/symbol_table.c

src/parser.tab.c src/parser.tab.h: src/parser.y
	$(YACC) -d -o src/parser.tab.c src/parser.y

src/lex.yy.c: src/lexer.l src/parser.tab.h
	$(LEX) -o src/lex.yy.c src/lexer.l

run: all
	./compilateur < tests/valides/admission.algo

clean:
	rm -f src/lex.yy.c src/parser.tab.c src/parser.tab.h compilateur compilateur.exe