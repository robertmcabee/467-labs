#include <signal.h>
#include <stdlib.h>
#include <stdio.h>
#include <unistd.h>
#include <string.h>

static volatile sig_atomic_t keep_running = 1;

static void sig_handler(int _)
{
    (void)_;
    keep_running = 0;
}

static void print_help(const char *program_name)
{
    printf("Usage: %s [-h] [-v] [-f FILE] [-p PATTERN]...\n", program_name);
    printf("\n");
    printf("Options:\n");
    printf("  -h           Show this help message and exit\n");
    printf("  -v           Use verbose output\n");
    printf("  -f FILE      Reads patterns from FILE\n");
    printf("  -p PATTERN   Display pattern in the format <value>,<time> (e.g.: 0xff,500)\n");
    printf("               Multiple -p options can be given in order\n");
}

static void cleanup_and_exit(int code, char **patterns, size_t pattern_count)
{
    for (size_t i = 0; i < pattern_count; ++i)
        free(patterns[i]);
    free(patterns);

    // TODO: reset LEDs

    exit(code);
}

static int get_ms(const char *pattern) //takes a string like "0x33,500" and returns 500
{

    char *copy = strdup(pattern);
    char *token = strtok(copy, ","); //skip first element
    token = strtok(NULL, ","); // get second element
    int result = atoi(token);
    free(copy);
    return result;
}

static char* get_hex(const char *pattern) //takes a string like "0x33,500" and returns "0x33"
{
    char *copy = strdup(pattern);
    char *token = strtok(copy, ",");
    char *result = strdup(token);
    free(copy);
    return result;
}

int main(int argc, char *argv[])
{

    signal(SIGINT, sig_handler);

    int option;
    char *filename = NULL;
    int flag_verbose = 0;
    int flag_file = 0;
    int flag_pattern = 0;

    size_t pattern_count = 0;
    size_t pattern_capacity = 4;
    char **patterns = malloc(pattern_capacity * sizeof(char *));
    if (!patterns) {
        perror("failed to malloc");
        return EXIT_FAILURE;
    }

    while ((option = getopt(argc, argv, "hvf:p:")) != -1) // parse args
    {
        switch (option)
        {
            case 'h':
                print_help(argv[0]);
                cleanup_and_exit(EXIT_SUCCESS, patterns, pattern_count);

            case 'v':
                flag_verbose = 1;
                break;

            case 'f':
                flag_file = 1;

                if (flag_pattern)
                {
                    puts("-p and -f are mutually exclusive");
                    print_help(argv[0]);
                    cleanup_and_exit(EXIT_FAILURE, patterns, pattern_count);
                }

                //TODO: replace this
                filename = optarg;
                patterns[pattern_count++] = strdup(optarg);
                if (!patterns[pattern_count - 1]) {
                    perror("failed to strdup");
                    cleanup_and_exit(EXIT_FAILURE, patterns, pattern_count);
                }
                break;

            case 'p':
                flag_pattern = 1;

                if (flag_file)
                {
                    puts("-p and -f are mutually exclusive");
                    print_help(argv[0]);
                    cleanup_and_exit(EXIT_FAILURE, patterns, pattern_count);
                }

                if (pattern_count >= pattern_capacity) {
                    pattern_capacity *= 2;
                    char **tmp = realloc(patterns, pattern_capacity * sizeof(char *));
                    if (!tmp) {
                        perror("failed to realloc");
                        cleanup_and_exit(EXIT_FAILURE, patterns, pattern_count);
                    }
                    patterns = tmp;
                    free(tmp);
                }
                patterns[pattern_count++] = strdup(optarg);
                if (!patterns[pattern_count - 1]) {
                    perror("failed to strdup");
                    cleanup_and_exit(EXIT_FAILURE, patterns, pattern_count);
                }
                break;

            default:
                print_help(argv[0]);
                cleanup_and_exit(EXIT_FAILURE, patterns, pattern_count);
        }
    }

    if (!flag_file && !flag_pattern) {
        puts("a (p)attern or a (f)ilename is required");
        print_help(argv[0]);
        cleanup_and_exit(EXIT_FAILURE, patterns, pattern_count);
    }

    if (flag_verbose)
        printf("Verbose mode enabled\n");

    if (flag_file)
        printf("Using file: %s\n", filename);

    if (flag_pattern) {
        printf("Using pattern: %s\n", patterns[0]);
    }

    int index = 0;
    while (keep_running) //main loop
    {
        char *hex_str = get_hex(patterns[index]);
        printf("%s\n", hex_str); //TODO: output to led
        if (index == pattern_count - 1)
        {
            index = 0;
        }
        else
        {
            index++;
        }
        int wait_time_ms = get_ms(patterns[index]);
        usleep(wait_time_ms * 1000); //usleep takes microseconds
    }

    puts("Stopped by signal SIGINT");
    cleanup_and_exit(EXIT_SUCCESS, patterns, pattern_count);
}
