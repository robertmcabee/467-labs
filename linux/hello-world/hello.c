#include <linux/module.h>

static int __init init_func(void) 
{
    printk(KERN_INFO "Hello world!\n");
    return 0;
}
module_init(init_func);

static void __exit cleanup_func(void) 
{
    printk(KERN_INFO "Goodbye world.\n");
}
module_exit(cleanup_func);

MODULE_AUTHOR("Robert McAbee");
MODULE_DESCRIPTION("Module to print hello world");
MODULE_LICENSE("GPL");