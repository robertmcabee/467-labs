#include <signal.h>
#include <stdlib.h>
#include <stdio.h>
#include <unistd.h>
#include <string.h>
#include <time.h>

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

static void print_verbose(char *hex_str, int time)
{
    char binary_str[9] = {0};
    unsigned int value = 0;
    sscanf(hex_str, "%x", &value);
    for (int i = 7; i >= 0; i--) {
        binary_str[7 - i] = (value & (1 << i)) ? '1' : '0';
    }
    printf("LED pattern = %s Display time = %d msec\n", binary_str, time);
}

static void append_pattern(char ***patterns,
                           size_t *pattern_count,
                           size_t *pattern_capacity,
                           const char *pattern_to_add)
{
    // Resize if full
    if (*pattern_count >= *pattern_capacity)
    {
        *pattern_capacity *= 2;
        char **tmp = realloc(*patterns, *pattern_capacity * sizeof(char *));
        if (!tmp)
        {
            perror("failed to realloc");
            cleanup_and_exit(EXIT_FAILURE, *patterns, *pattern_count);
        }
        *patterns = tmp;
    }
    // Add new string
    (*patterns)[*pattern_count] = strdup(pattern_to_add);
    if (!(*patterns)[*pattern_count])
    {
        perror("failed to strdup");
        cleanup_and_exit(EXIT_FAILURE, *patterns, *pattern_count);
    }

    (*pattern_count)++;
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
    if (!patterns)
    {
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
                filename = optarg;

                if (flag_pattern)
                {
                    puts("-p and -f are mutually exclusive");
                    print_help(argv[0]);
                    cleanup_and_exit(EXIT_FAILURE, patterns, pattern_count);
                }
                FILE *fptr;
                fptr = fopen(filename, "r");
                if (!fptr)
                {
                    perror("failed to open file");
                }
                char buffer[64];
                while (fgets(buffer, sizeof(buffer), fptr)) //read file
                {
                    append_pattern(&patterns, &pattern_count, &pattern_capacity, buffer);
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
                char *pattern = strdup(optarg);
                append_pattern(&patterns, &pattern_count, &pattern_capacity, pattern);
                break;

            default:
                print_help(argv[0]);
                cleanup_and_exit(EXIT_FAILURE, patterns, pattern_count);
        }
    }

    if (!flag_file && !flag_pattern)
    {
        puts("a (p)attern or a (f)ilename is required");
        print_help(argv[0]);
        cleanup_and_exit(EXIT_FAILURE, patterns, pattern_count);
    }

    if (flag_verbose)
        printf("Verbose mode enabled\n");

    if (flag_file)
        printf("Using file: %s\n", filename);

    if (flag_pattern)
        printf("Using pattern: %s\n", patterns[0]);

    int index = 0;
    while (keep_running) //main loop
    {
        char *hex_str = get_hex(patterns[index]);
        //TODO: output to led
        if (index == pattern_count - 1)
        {
            index = 0;
        }
        else
        {
            index++;
        }
        int wait_time_ms = get_ms(patterns[index]);
        if (flag_verbose)
        {
            print_verbose(hex_str, wait_time_ms);
        }
        usleep(wait_time_ms * 1000); //usleep takes microseconds
    }

    puts("Stopped by signal SIGINT");
    cleanup_and_exit(EXIT_SUCCESS, patterns, pattern_count);
}
