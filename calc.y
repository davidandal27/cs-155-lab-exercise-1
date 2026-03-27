%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdarg.h>
#include <math.h>

typedef struct Node {
    char *value;
    struct Node **children;
    int children_count;
} Node;

int depth = 0;

void yyerror(const char *msg);
Node *create_leaf(char *value);
Node *create_node(char *value, int children_count, ...);
void indent();
void print_tree(Node *n);
int yylex(void);
%}

%union {
    int ival;
    double fval;
    struct Node *node;
}

%token <ival> NUM <fval> FNUM
%token PLUS MINUS TIMES DIVIDE POW LPAREN RPAREN

%left PLUS MINUS
%left TIMES DIVIDE
%right POW
%right UMINUS

%type <node> expr term factor

%%

program:
    expr { print_tree($1); }
    ;

expr:
    expr PLUS term      { $$ = create_node("expr", 3, $1, create_leaf("+"), $3); }
    | expr MINUS term   { $$ = create_node("expr", 3, $1, create_leaf("-"), $3); }
    | term              { $$ = create_node("expr", 1, $1); }
    ;

term:
    term TIMES factor       { $$ = create_node("term", 3, $1, create_leaf("*"), $3); }
    | term DIVIDE factor    { $$ = create_node("term", 3, $1, create_leaf("/"), $3); }
    | factor                { $$ = create_node("term", 1, $1); }
    ;

factor:
    NUM                          { char num[32]; sprintf(num, "%d", $1); $$ = create_node("factor", 1, create_leaf(num)); }
    | factor POW factor          { $$ = create_node("factor", 3, $1, create_leaf("^"), $3); }
    | LPAREN expr RPAREN         { $$ = create_node("factor", 3, create_leaf("("), $2, create_leaf(")")); }
    | MINUS factor %prec UMINUS  { $$ = create_node("factor", 2, create_leaf("-"), $2); }
    ;

%%

Node *create_leaf(char *value) {
    Node *leaf = malloc(sizeof(Node));
    leaf->value = strdup(value);
    leaf->children = NULL;
    leaf->children_count = 0;
    return leaf;
}

Node *create_node(char *value, int children_count, ...) {
    Node *node = malloc(sizeof(Node));
    node->value = strdup(value);
    node->children_count = children_count;
    node->children = malloc(children_count * sizeof(Node *));

    va_list args;
    va_start(args, children_count);
    for (int index = 0; index < children_count; index++)
        node->children[index] = va_arg(args, Node *);
    va_end(args);
    return node;
}

void indent() {
    for (int index = 0; index < depth * 2; index++)
        printf(" ");
}

void print_tree(Node *node) {
    indent();
    printf("%s\n", node->value);

    depth++;
    for (int index = 0; index < node->children_count; index++)
        print_tree(node->children[index]);
    depth--;
}

void yyerror(const char *msg) {
    fprintf(stderr, "Parse error: %s\n", msg);
}

int main(void) {
    return yyparse();
}
