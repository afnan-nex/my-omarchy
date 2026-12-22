#define _GNU_SOURCE
#include <dirent.h>
#include <errno.h>
#include <fcntl.h>
#include <linux/input.h>
#include <linux/uinput.h>
#include <poll.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>
#include <time.h>
#include <unistd.h>

#define BITS_PER_LONG (sizeof(unsigned long) * 8)
#define NBITS(x) ((((x)-1) / BITS_PER_LONG) + 1)
#define TEST_BIT(bit, arr) ((arr[(bit) / BITS_PER_LONG] >> ((bit) % BITS_PER_LONG)) & 1UL)

static uint64_t now_ms(void) {
    struct timespec ts;
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return (uint64_t)ts.tv_sec * 1000ULL + (uint64_t)(ts.tv_nsec / 1000000ULL);
}

static bool str_contains_ci(const char *hay, const char *needle) {
    size_t nlen = strlen(needle);
    for (const char *p = hay; *p; p++) {
        if (strncasecmp(p, needle, nlen) == 0)
            return true;
    }
    return false;
}

static int find_touchpad(struct input_absinfo *abs_x, struct input_absinfo *abs_y) {
    DIR *d = opendir("/dev/input");
    if (!d)
        return -1;

    struct dirent *ent;
    int found_fd = -1;
    while ((ent = readdir(d)) != NULL) {
        if (strncmp(ent->d_name, "event", 5) != 0)
            continue;
        char path[300];
        snprintf(path, sizeof(path), "/dev/input/%s", ent->d_name);
        int fd = open(path, O_RDONLY | O_NONBLOCK);
        if (fd < 0)
            continue;

        char name[256] = {0};
        if (ioctl(fd, EVIOCGNAME(sizeof(name)), name) < 0) {
            close(fd);
            continue;
        }
        if (!str_contains_ci(name, "touchpad") && !str_contains_ci(name, "trackpad")) {
            close(fd);
            continue;
        }

        unsigned long evbits[NBITS(EV_MAX)] = {0};
        unsigned long absbits[NBITS(ABS_MAX)] = {0};
        unsigned long keybits[NBITS(KEY_MAX)] = {0};
        if (ioctl(fd, EVIOCGBIT(0, sizeof(evbits)), evbits) < 0 ||
            !TEST_BIT(EV_ABS, evbits) || !TEST_BIT(EV_KEY, evbits)) {
            close(fd);
            continue;
        }
        ioctl(fd, EVIOCGBIT(EV_ABS, sizeof(absbits)), absbits);
        ioctl(fd, EVIOCGBIT(EV_KEY, sizeof(keybits)), keybits);
        if (!TEST_BIT(ABS_X, absbits) || !TEST_BIT(ABS_Y, absbits) ||
            !TEST_BIT(BTN_TOOL_FINGER, keybits)) {
            close(fd);
            continue;
        }

        if (ioctl(fd, EVIOCGABS(ABS_X), abs_x) < 0 ||
            ioctl(fd, EVIOCGABS(ABS_Y), abs_y) < 0) {
            close(fd);
            continue;
        }

        fprintf(stderr, "touchpad-edgemotion: attached %s (%s) X=[%d..%d] Y=[%d..%d]\n",
                path, name, abs_x->minimum, abs_x->maximum, abs_y->minimum, abs_y->maximum);
        found_fd = fd;
        break;
    }
    closedir(d);
    return found_fd;
}

static int create_uinput_mouse(void) {
    int fd = open("/dev/uinput", O_WRONLY | O_NONBLOCK);
    if (fd < 0)
        return -1;

    ioctl(fd, UI_SET_EVBIT, EV_REL);
    ioctl(fd, UI_SET_RELBIT, REL_X);
    ioctl(fd, UI_SET_RELBIT, REL_Y);
    ioctl(fd, UI_SET_EVBIT, EV_KEY);
    ioctl(fd, UI_SET_KEYBIT, BTN_LEFT);
    ioctl(fd, UI_SET_KEYBIT, BTN_SIDE);
    ioctl(fd, UI_SET_KEYBIT, BTN_EXTRA);
    ioctl(fd, UI_SET_KEYBIT, BTN_FORWARD);
    ioctl(fd, UI_SET_KEYBIT, BTN_TASK);
    ioctl(fd, UI_SET_EVBIT, EV_SYN);

    struct uinput_setup usetup;
    memset(&usetup, 0, sizeof(usetup));
    usetup.id.bustype = BUS_VIRTUAL;
    usetup.id.vendor = 0x1234;
    usetup.id.product = 0x5678;
    snprintf(usetup.name, UINPUT_MAX_NAME_SIZE, "Touchpad EdgeMotion Virtual Mouse");

    if (ioctl(fd, UI_DEV_SETUP, &usetup) < 0 || ioctl(fd, UI_DEV_CREATE) < 0) {
        close(fd);
        return -1;
    }
    return fd;
}

static int create_uinput_keys(void) {
    int fd = open("/dev/uinput", O_WRONLY | O_NONBLOCK);
    if (fd < 0)
        return -1;

    ioctl(fd, UI_SET_EVBIT, EV_KEY);
    ioctl(fd, UI_SET_KEYBIT, KEY_BRIGHTNESSDOWN);
    ioctl(fd, UI_SET_KEYBIT, KEY_BRIGHTNESSUP);
    ioctl(fd, UI_SET_KEYBIT, KEY_VOLUMEDOWN);
    ioctl(fd, UI_SET_KEYBIT, KEY_VOLUMEUP);
    ioctl(fd, UI_SET_EVBIT, EV_SYN);

    struct uinput_setup usetup;
    memset(&usetup, 0, sizeof(usetup));
    usetup.id.bustype = BUS_VIRTUAL;
    usetup.id.vendor = 0x1234;
    usetup.id.product = 0x5679;
    snprintf(usetup.name, UINPUT_MAX_NAME_SIZE, "Touchpad EdgeMotion Virtual Keys");

    if (ioctl(fd, UI_DEV_SETUP, &usetup) < 0 || ioctl(fd, UI_DEV_CREATE) < 0) {
        close(fd);
        return -1;
    }
    return fd;
}

static void emit_rel(int ufd, int dx, int dy) {
    struct input_event ev[3];
    memset(ev, 0, sizeof(ev));
    int n = 0;
    if (dx != 0) {
        ev[n].type = EV_REL;
        ev[n].code = REL_X;
        ev[n].value = dx;
        n++;
    }
    if (dy != 0) {
        ev[n].type = EV_REL;
        ev[n].code = REL_Y;
        ev[n].value = dy;
        n++;
    }
    if (n == 0)
        return;
    ev[n].type = EV_SYN;
    ev[n].code = SYN_REPORT;
    ev[n].value = 0;
    n++;
    ssize_t unused = write(ufd, ev, (size_t)n * sizeof(struct input_event));
    (void)unused;
}

static void emit_btn(int ufd, unsigned short code) {
    struct input_event ev[2];
    memset(ev, 0, sizeof(ev));
    ev[0].type = EV_KEY;
    ev[0].code = code;
    ev[0].value = 1;
    ev[1].type = EV_SYN;
    ev[1].code = SYN_REPORT;
    ev[1].value = 0;
    ssize_t u1 = write(ufd, ev, sizeof(ev));
    (void)u1;
    usleep(10000);
    ev[0].value = 0;
    ssize_t u2 = write(ufd, ev, sizeof(ev));
    (void)u2;
}

static double edge_speed_from_depth(double depth) {
    if (depth < 0.0) depth = 0.0;
    if (depth > 1.0) depth = 1.0;
    // Start of edge: 30% of 1.5 = 0.45 | Mid: 60% of 3.25 = 1.95 | Outer edge/corner: 100% = 5.0
    if (depth <= 0.5)
        return 0.45 + (depth / 0.5) * (1.95 - 0.45);
    return 1.95 + ((depth - 0.5) / 0.5) * (5.0 - 1.95);
}

static double edge_speed(int val, int min_v, int max_v) {
    int span = max_v - min_v;
    if (span <= 0)
        return 0.0;
    int margin = (span * 8) / 100; // outer 8% edge zone
    if (margin < 10)
        margin = 10;

    if (val < min_v + margin) {
        double depth = (double)((min_v + margin) - val) / (double)margin;
        return -edge_speed_from_depth(depth);
    }
    if (val > max_v - margin) {
        double depth = (double)(val - (max_v - margin)) / (double)margin;
        return edge_speed_from_depth(depth);
    }
    return 0.0;
}

int main(void) {
    int ufd = create_uinput_mouse();
    if (ufd < 0) {
        perror("touchpad-edgemotion: /dev/uinput mouse");
        return 1;
    }
    int kfd = create_uinput_keys();
    if (kfd < 0) {
        perror("touchpad-edgemotion: /dev/uinput keys");
        ioctl(ufd, UI_DEV_DESTROY);
        close(ufd);
        return 1;
    }

    for (;;) {
        struct input_absinfo abs_x, abs_y;
        int tfd = find_touchpad(&abs_x, &abs_y);
        if (tfd < 0) {
            sleep(2);
            continue;
        }

        int cur_x = (abs_x.minimum + abs_x.maximum) / 2;
        int cur_y = (abs_y.minimum + abs_y.maximum) / 2;
        bool btn_left = false;
        bool f1 = false, f2 = false, f3 = false, f4 = false, f5 = false;

        // Tap-and-drag state tracking
        bool prev_f1 = false;
        bool tap_down = false;
        bool tap_dragging = false;
        bool was_in_interior = false;
        uint64_t tap_down_ms = 0;
        uint64_t tap_up_ms = 0;
        int tap_start_x = 0, tap_start_y = 0;
        double acc_x = 0.0, acc_y = 0.0;

        // 4-finger tap -> BTN_TASK (mouse:279); 5-finger tap -> BTN_SIDE (mouse:275)
        bool prev_any = false;
        bool q_seen = false;
        bool p_seen = false;
        bool q_moved = false;
        uint64_t q_down_ms = 0;
        int q_start_x = 0, q_start_y = 0;
        int mt_slot = 0;

        // 1-finger hold + 2-finger double-tap (1 -> 3 -> 1 -> 3 -> 1) -> emits BTN_EXTRA (mouse:276)
        enum { HT_IDLE = 0, HT_TAP1_DOWN, HT_WAIT_TAP2, HT_TAP2_DOWN };
        int ht_state = HT_IDLE;
        uint64_t ht_down_ms = 0;
        uint64_t ht_tap1_up_ms = 0;
        uint64_t ht_last_one_ms = 0;
        bool ht_was_resting = false;

        // 3-finger hold (600ms stationary) -> emits BTN_FORWARD (mouse:277) for SUPER + A
        bool h3_active = false;
        bool h3_moved = false;
        bool h3_fired = false;
        uint64_t h3_start_ms = 0;
        int h3_start_x = 0, h3_start_y = 0;

        // 5-finger vertical drag -> KEY_BRIGHTNESSUP / KEY_BRIGHTNESSDOWN
        bool b_active = false;
        bool b_dragging = false;
        int b_last_y = 0;
        int b_acc = 0;

        // 4-finger vertical drag -> KEY_VOLUMEUP / KEY_VOLUMEDOWN (separate from 5-finger brightness)
        bool v_active = false;
        bool v_dragging = false;
        int v_last_y = 0;
        int v_acc = 0;

        for (;;) {
            bool active_drag = (btn_left || tap_dragging) && f1 && !f2 && !f3 && !f4 && !f5;
            bool h3_pending = h3_active && !h3_moved && !h3_fired;
            struct pollfd pfd = { .fd = tfd, .events = POLLIN, .revents = 0 };
            int timeout_ms = active_drag ? 16 : (h3_pending ? 50 : 250);
            int pr = poll(&pfd, 1, timeout_ms);
            if (pr < 0) {
                if (errno == EINTR)
                    continue;
                break;
            }
            if (pfd.revents & (POLLERR | POLLHUP | POLLNVAL))
                break;

            if (pfd.revents & POLLIN) {
                struct input_event ev;
                ssize_t r;
                while ((r = read(tfd, &ev, sizeof(ev))) == (ssize_t)sizeof(ev)) {
                    if (ev.type == EV_ABS) {
                        if (ev.code == ABS_MT_SLOT)
                            mt_slot = ev.value;
                        else if (ev.code == ABS_X || (ev.code == ABS_MT_POSITION_X && mt_slot == 0))
                            cur_x = ev.value;
                        else if (ev.code == ABS_Y || (ev.code == ABS_MT_POSITION_Y && mt_slot == 0))
                            cur_y = ev.value;
                    } else if (ev.type == EV_KEY) {
                        if (ev.code == BTN_LEFT)
                            btn_left = (ev.value != 0);
                        else if (ev.code == BTN_TOOL_FINGER)
                            f1 = (ev.value != 0);
                        else if (ev.code == BTN_TOOL_DOUBLETAP)
                            f2 = (ev.value != 0);
                        else if (ev.code == BTN_TOOL_TRIPLETAP)
                            f3 = (ev.value != 0);
                        else if (ev.code == BTN_TOOL_QUADTAP)
                            f4 = (ev.value != 0);
                        else if (ev.code == BTN_TOOL_QUINTTAP)
                            f5 = (ev.value != 0);
                    } else if (ev.type == EV_SYN && ev.code == SYN_REPORT) {
                        uint64_t t = now_ms();
                        int span_x = abs_x.maximum - abs_x.minimum;
                        int span_y = abs_y.maximum - abs_y.minimum;
                        bool any_finger = f1 || f2 || f3 || f4 || f5;
                        bool in_edge = (edge_speed(cur_x, abs_x.minimum, abs_x.maximum) != 0.0 ||
                                        edge_speed(cur_y, abs_y.minimum, abs_y.maximum) != 0.0);

                        // 4- & 5-finger tap state machine (slot 0 / ABS_X,Y so spread fingers don't fake motion)
                        if (any_finger && !prev_any) {
                            q_down_ms = t;
                            p_seen = f5;
                            q_seen = f4 && !f5;
                            q_moved = false;
                            q_start_x = cur_x;
                            q_start_y = cur_y;
                        } else if (any_finger) {
                            if (f5 && !p_seen) {
                                p_seen = true;
                                q_seen = false;
                                q_start_x = cur_x;
                                q_start_y = cur_y;
                            } else if (f4 && !q_seen && !p_seen) {
                                q_seen = true;
                                q_start_x = cur_x;
                                q_start_y = cur_y;
                            } else if ((q_seen || p_seen) && !q_moved && (f4 || f5)) {
                                if (abs(cur_x - q_start_x) > span_x / 10 ||
                                    abs(cur_y - q_start_y) > span_y / 10) {
                                    q_moved = true;
                                }
                            }
                        } else if (!any_finger && prev_any) {
                            if (!q_moved && (t - q_down_ms) <= 450) {
                                if (p_seen)
                                    emit_btn(ufd, BTN_SIDE);
                                else if (q_seen)
                                    emit_btn(ufd, BTN_TASK);
                            }
                            p_seen = false;
                            q_seen = false;
                            q_moved = false;
                        }
                        prev_any = any_finger;

                        // 1-finger hold + 2-finger double-tap state machine
                        int fg = f5 ? 5 : (f4 ? 4 : (f3 ? 3 : (f2 ? 2 : (f1 ? 1 : 0))));
                        if (fg == 0 || fg >= 4) {
                            ht_state = HT_IDLE;
                            ht_was_resting = false;
                            ht_last_one_ms = 0;
                        } else if (fg == 1) {
                            if (ht_state == HT_TAP1_DOWN) {
                                if ((t - ht_down_ms) <= 300) {
                                    ht_state = HT_WAIT_TAP2;
                                    ht_tap1_up_ms = t;
                                } else {
                                    ht_state = HT_IDLE;
                                }
                            } else if (ht_state == HT_TAP2_DOWN) {
                                if ((t - ht_down_ms) <= 300) {
                                    emit_btn(ufd, BTN_EXTRA);
                                }
                                ht_state = HT_IDLE;
                            } else if (ht_state == HT_WAIT_TAP2 && (t - ht_tap1_up_ms) > 450) {
                                ht_state = HT_IDLE;
                            }
                            ht_last_one_ms = t;
                            ht_was_resting = true;
                        } else if (fg == 3) {
                            if (ht_state == HT_IDLE && ht_was_resting && ht_last_one_ms != 0 && (t - ht_last_one_ms) <= 150) {
                                ht_state = HT_TAP1_DOWN;
                                ht_down_ms = t;
                            } else if (ht_state == HT_WAIT_TAP2 && (t - ht_tap1_up_ms) <= 450 && ht_last_one_ms != 0 && (t - ht_last_one_ms) <= 150) {
                                ht_state = HT_TAP2_DOWN;
                                ht_down_ms = t;
                            } else if ((ht_state == HT_TAP1_DOWN || ht_state == HT_TAP2_DOWN) && (t - ht_down_ms) > 300) {
                                ht_state = HT_IDLE;
                                ht_was_resting = false;
                            }
                        }

                        // 5-finger vertical drag -> continuous brightness control (deadzone preserves 5-finger tap)
                        if (f5) {
                            v_active = false;
                            v_dragging = false;
                            v_acc = 0;
                            int b_step = span_y / 22;
                            int b_deadzone = span_y / 14;
                            if (b_step < 20) b_step = 20;
                            if (!b_active) {
                                b_active = true;
                                b_dragging = false;
                                b_last_y = cur_y;
                                b_acc = 0;
                            } else {
                                b_acc += (cur_y - b_last_y);
                                b_last_y = cur_y;
                                if (!b_dragging && abs(b_acc) >= b_deadzone) {
                                    b_dragging = true;
                                    q_moved = true;
                                }
                                if (b_dragging) {
                                    int steps = 0;
                                    while (b_acc <= -b_step && steps < 5) {
                                        emit_btn(kfd, KEY_BRIGHTNESSUP);
                                        b_acc += b_step;
                                        steps++;
                                    }
                                    while (b_acc >= b_step && steps < 5) {
                                        emit_btn(kfd, KEY_BRIGHTNESSDOWN);
                                        b_acc -= b_step;
                                        steps++;
                                    }
                                }
                            }
                        } else {
                            b_active = false;
                            b_dragging = false;
                            b_acc = 0;
                        }

                        // 4-finger vertical drag -> continuous volume control (only when 5th finger is NOT down)
                        if (f4 && !f5) {
                            int v_step = span_y / 22;
                            int v_deadzone = span_y / 14;
                            if (v_step < 20) v_step = 20;
                            if (!v_active) {
                                v_active = true;
                                v_dragging = false;
                                v_last_y = cur_y;
                                v_acc = 0;
                            } else {
                                v_acc += (cur_y - v_last_y);
                                v_last_y = cur_y;
                                if (!v_dragging && abs(v_acc) >= v_deadzone) {
                                    v_dragging = true;
                                    q_moved = true;
                                }
                                if (v_dragging) {
                                    int steps = 0;
                                    while (v_acc <= -v_step && steps < 5) {
                                        emit_btn(kfd, KEY_VOLUMEUP);
                                        v_acc += v_step;
                                        steps++;
                                    }
                                    while (v_acc >= v_step && steps < 5) {
                                        emit_btn(kfd, KEY_VOLUMEDOWN);
                                        v_acc -= v_step;
                                        steps++;
                                    }
                                }
                            }
                        } else {
                            v_active = false;
                            v_dragging = false;
                            v_acc = 0;
                        }

                        // 3-finger hold tracking (600ms stationary -> Select all)
                        if (fg == 3) {
                            if (!h3_active) {
                                h3_active = true;
                                h3_moved = false;
                                h3_fired = false;
                                h3_start_ms = t;
                                h3_start_x = cur_x;
                                h3_start_y = cur_y;
                            } else if (!h3_moved && !h3_fired) {
                                if (abs(cur_x - h3_start_x) > span_x / 12 ||
                                    abs(cur_y - h3_start_y) > span_y / 12) {
                                    h3_moved = true;
                                }
                            }
                        } else {
                            h3_active = false;
                            h3_moved = false;
                            h3_fired = false;
                        }

                        if (f1 && !prev_f1 && !f2 && !f3 && !f4) {
                            was_in_interior = !in_edge;
                            if (tap_up_ms != 0 && (t - tap_up_ms) <= 220 &&
                                abs(cur_x - tap_start_x) < span_x / 10 &&
                                abs(cur_y - tap_start_y) < span_y / 10 &&
                                !in_edge) {
                                tap_dragging = true;
                                tap_up_ms = 0;
                            } else {
                                tap_up_ms = 0;
                                tap_down = true;
                                tap_down_ms = t;
                                tap_start_x = cur_x;
                                tap_start_y = cur_y;
                            }
                        } else if (f1 && !f2 && !f3 && !f4) {
                            if (!in_edge)
                                was_in_interior = true;
                        } else if (!f1 && prev_f1) {
                            if (tap_dragging) {
                                tap_dragging = false;
                            } else if (tap_down && (t - tap_down_ms) >= 20 && (t - tap_down_ms) <= 200) {
                                if (abs(cur_x - tap_start_x) < span_x / 20 &&
                                    abs(cur_y - tap_start_y) < span_y / 20 &&
                                    !in_edge) {
                                    tap_up_ms = t;
                                }
                            }
                            tap_down = false;
                            was_in_interior = false;
                        }
                        if (f2 || f3 || f4) {
                            tap_down = false;
                            tap_dragging = false;
                            was_in_interior = false;
                            tap_up_ms = 0;
                        }
                        prev_f1 = f1;
                    }
                }
                if (r < 0 && errno != EAGAIN && errno != EWOULDBLOCK)
                    break;
            }

            // Check 3-finger hold timer even when no new input events arrive
            if (h3_active && !h3_moved && !h3_fired && f3 && !f4 && !f5) {
                if ((now_ms() - h3_start_ms) >= 600) {
                    emit_btn(ufd, BTN_FORWARD);
                    h3_fired = true;
                }
            }

            if ((btn_left || tap_dragging) && was_in_interior && f1 && !f2 && !f3 && !f4) {
                acc_x += edge_speed(cur_x, abs_x.minimum, abs_x.maximum);
                acc_y += edge_speed(cur_y, abs_y.minimum, abs_y.maximum);
                int dx = (int)acc_x;
                int dy = (int)acc_y;
                acc_x -= dx;
                acc_y -= dy;
                if (dx != 0 || dy != 0)
                    emit_rel(ufd, dx, dy);
            } else {
                acc_x = 0.0;
                acc_y = 0.0;
            }
        }

        close(tfd);
        sleep(1);
    }

    ioctl(kfd, UI_DEV_DESTROY);
    close(kfd);
    ioctl(ufd, UI_DEV_DESTROY);
    close(ufd);
    return 0;
}
