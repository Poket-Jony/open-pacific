.class public final Lcom/oculus/bleremote/VirtualXbox;
.super Ljava/lang/Object;
.source "VirtualXbox.java"


# static fields
.field private static directReady:Z

.field private static probeLast:J
.field private static probeStatus:I

.field private static final SCALE:D = 0.0010653

.field private static final SPEED:D = 1.5

.field private static final STATE:Ljava/lang/String; = "/data/user/0/com.oculus.os.trackingservice/virtual_xbox_state"

.field private static buttons:I

.field private static final gravity:[D

.field private static last:J

.field private static lastOK:J

.field private static lx:I

.field private static ly:I

.field private static final magnet:[D

.field private static phase:D

.field private static reported:Z

.field private static rx:I

.field private static ry:I


# direct methods
.method static constructor <clinit>()V
    .registers 3

    .line 13
    const v0, 0x8000

    sput v0, Lcom/oculus/bleremote/VirtualXbox;->lx:I

    sput v0, Lcom/oculus/bleremote/VirtualXbox;->ly:I

    .line 14
    sput v0, Lcom/oculus/bleremote/VirtualXbox;->rx:I

    sput v0, Lcom/oculus/bleremote/VirtualXbox;->ry:I

    .line 15
    const/4 v0, 0x0

    sput v0, Lcom/oculus/bleremote/VirtualXbox;->buttons:I

    .line 17
    const-wide/16 v1, 0x0

    sput-wide v1, Lcom/oculus/bleremote/VirtualXbox;->last:J

    sput-wide v1, Lcom/oculus/bleremote/VirtualXbox;->lastOK:J

    .line 18
    sput-boolean v0, Lcom/oculus/bleremote/VirtualXbox;->reported:Z

    .line 20
    const-wide/16 v0, 0x0

    sput-wide v0, Lcom/oculus/bleremote/VirtualXbox;->phase:D

    .line 22
    const/4 v0, 0x3

    new-array v1, v0, [D

    fill-array-data v1, :array_2a

    sput-object v1, Lcom/oculus/bleremote/VirtualXbox;->gravity:[D

    .line 23
    new-array v0, v0, [D

    fill-array-data v0, :array_3a

    sput-object v0, Lcom/oculus/bleremote/VirtualXbox;->magnet:[D

    return-void

    :array_2a
    .array-data 8
        0x0
        0x4060000000000000L    # 128.0
        0x0
    .end array-data

    :array_3a
    .array-data 8
        0x4069000000000000L    # 200.0
        0x0
        0x0
    .end array-data
.end method

.method public constructor <init>()V
    .registers 1

    .line 5
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    return-void
.end method

.method private static axis(I)D
    .registers 7

    .line 76
    add-int/lit16 p0, p0, -0x8000

    int-to-double v0, p0

    const-wide/high16 v2, 0x40e0000000000000L    # 32768.0

    div-double/2addr v0, v2

    .line 78
    const-wide/high16 v2, 0x3ff0000000000000L    # 1.0

    invoke-static {v2, v3, v0, v1}, Ljava/lang/Math;->min(DD)D

    move-result-wide v0

    const-wide/high16 v2, -0x4010000000000000L    # -1.0

    invoke-static {v2, v3, v0, v1}, Ljava/lang/Math;->max(DD)D

    move-result-wide v0

    .line 80
    invoke-static {v0, v1}, Ljava/lang/Math;->abs(D)D

    move-result-wide v2

    const-wide/high16 v4, 0x3fc0000000000000L    # 0.125

    cmpg-double p0, v2, v4

    if-gez p0, :cond_1f

    const-wide/16 v0, 0x0

    return-wide v0

    .line 82
    :cond_1f
    nop

    .line 83
    invoke-static {v0, v1}, Ljava/lang/Math;->abs(D)D

    move-result-wide v2

    sub-double/2addr v2, v4

    const-wide/high16 v4, 0x3fec000000000000L    # 0.875

    div-double/2addr v2, v4

    .line 82
    invoke-static {v2, v3, v0, v1}, Ljava/lang/Math;->copySign(DD)D

    move-result-wide v0

    return-wide v0
.end method

.method public static fill([B[B)V
    .registers 20

    .line 115
    move-object/from16 v0, p0

    move-object/from16 v1, p1

    invoke-static {}, Ljava/lang/System;->nanoTime()J

    move-result-wide v2

    .line 117
    sget-wide v4, Lcom/oculus/bleremote/VirtualXbox;->last:J

    const-wide/16 v6, 0x0

    cmp-long v6, v4, v6

    if-nez v6, :cond_16

    const-wide v4, 0x3f847ae147ae147bL    # 0.01

    goto :goto_28

    .line 118
    :cond_16
    sub-long v4, v2, v4

    long-to-double v4, v4

    const-wide v6, 0x41cdcd6500000000L    # 1.0E9

    div-double/2addr v4, v6

    const-wide v6, 0x3fa1eb851eb851ecL    # 0.035

    invoke-static {v6, v7, v4, v5}, Ljava/lang/Math;->min(DD)D

    move-result-wide v4

    .line 120
    :goto_28
    sput-wide v2, Lcom/oculus/bleremote/VirtualXbox;->last:J

    .line 122
    invoke-static {v2, v3}, Lcom/oculus/bleremote/VirtualXbox;->readState(J)V

    .line 124
    sget v2, Lcom/oculus/bleremote/VirtualXbox;->ly:I

    invoke-static {v2}, Lcom/oculus/bleremote/VirtualXbox;->axis(I)D

    move-result-wide v2

    neg-double v2, v2

    const-wide/high16 v6, 0x3ff8000000000000L    # 1.5

    mul-double/2addr v2, v6

    .line 125
    sget v8, Lcom/oculus/bleremote/VirtualXbox;->lx:I

    invoke-static {v8}, Lcom/oculus/bleremote/VirtualXbox;->axis(I)D

    move-result-wide v8

    neg-double v8, v8

    mul-double v15, v8, v6

    .line 126
    nop

    .line 128
    sget-object v6, Lcom/oculus/bleremote/VirtualXbox;->gravity:[D

    const-wide/16 v11, 0x0

    move-wide v7, v2

    move-wide v9, v15

    move-wide v13, v4

    invoke-static/range {v6 .. v14}, Lcom/oculus/bleremote/VirtualXbox;->rotate([DDDDD)V

    .line 129
    sget-object v6, Lcom/oculus/bleremote/VirtualXbox;->magnet:[D

    invoke-static/range {v6 .. v14}, Lcom/oculus/bleremote/VirtualXbox;->rotate([DDDDD)V

    .line 131
    const/4 v6, 0x2

    :goto_51
    const/16 v7, 0x14

    const-wide/16 v8, 0x0

    if-ge v6, v7, :cond_73

    .line 132
    const-wide v10, 0x3f5174312a447728L    # 0.0010653

    div-double v12, v2, v10

    double-to-int v7, v12

    invoke-static {v0, v6, v7}, Lcom/oculus/bleremote/VirtualXbox;->put16([BII)V

    .line 133
    add-int/lit8 v7, v6, 0x2

    div-double v10, v15, v10

    double-to-int v10, v10

    invoke-static {v0, v7, v10}, Lcom/oculus/bleremote/VirtualXbox;->put16([BII)V

    .line 134
    add-int/lit8 v7, v6, 0x4

    double-to-int v8, v8

    invoke-static {v0, v7, v8}, Lcom/oculus/bleremote/VirtualXbox;->put16([BII)V

    .line 131
    add-int/lit8 v6, v6, 0x6

    goto :goto_51

    .line 137
    :cond_73
    const/4 v0, 0x0

    move v2, v0

    :goto_75
    const/4 v3, 0x3

    if-ge v2, v3, :cond_9b

    .line 138
    mul-int/lit8 v3, v2, 0x2

    add-int/lit8 v6, v3, 0x2

    sget-object v7, Lcom/oculus/bleremote/VirtualXbox;->gravity:[D

    aget-wide v10, v7, v2

    .line 139
    invoke-static {v10, v11}, Ljava/lang/Math;->round(D)J

    move-result-wide v10

    long-to-int v7, v10

    and-int/lit16 v7, v7, 0xfff

    .line 138
    invoke-static {v1, v6, v7}, Lcom/oculus/bleremote/VirtualXbox;->put16([BII)V

    .line 141
    add-int/lit8 v3, v3, 0x8

    sget-object v6, Lcom/oculus/bleremote/VirtualXbox;->magnet:[D

    aget-wide v10, v6, v2

    .line 142
    invoke-static {v10, v11}, Ljava/lang/Math;->round(D)J

    move-result-wide v6

    long-to-int v6, v6

    .line 141
    invoke-static {v1, v3, v6}, Lcom/oculus/bleremote/VirtualXbox;->put16([BII)V

    .line 137
    add-int/lit8 v2, v2, 0x1

    goto :goto_75

    .line 145
    :cond_9b
    nop

    .line 147
    sget v2, Lcom/oculus/bleremote/VirtualXbox;->buttons:I

    and-int/lit8 v3, v2, 0x1

    if-eqz v3, :cond_a3

    const/4 v0, 0x4

    .line 148
    :cond_a3
    and-int/lit8 v3, v2, 0x2

    if-eqz v3, :cond_a9

    or-int/lit8 v0, v0, 0x2

    .line 149
    :cond_a9
    const/16 v3, 0x10

    and-int/2addr v2, v3

    if-eqz v2, :cond_b0

    or-int/lit8 v0, v0, 0x8

    .line 151
    :cond_b0
    sget v2, Lcom/oculus/bleremote/VirtualXbox;->rx:I

    invoke-static {v2}, Lcom/oculus/bleremote/VirtualXbox;->axis(I)D

    move-result-wide v6

    .line 152
    sget v2, Lcom/oculus/bleremote/VirtualXbox;->ry:I

    invoke-static {v2}, Lcom/oculus/bleremote/VirtualXbox;->axis(I)D

    move-result-wide v10

    .line 154
    nop

    .line 155
    nop

    .line 157
    invoke-static {v6, v7}, Ljava/lang/Math;->abs(D)D

    move-result-wide v12

    invoke-static {v10, v11}, Ljava/lang/Math;->abs(D)D

    move-result-wide v14

    add-double/2addr v12, v14

    cmpl-double v2, v12, v8

    const/16 v12, 0xa0

    if-lez v2, :cond_fd

    .line 159
    sget-wide v8, Lcom/oculus/bleremote/VirtualXbox;->phase:D

    add-double/2addr v8, v4

    const-wide v4, 0x3fd3333333333333L    # 0.3

    rem-double/2addr v8, v4

    sput-wide v8, Lcom/oculus/bleremote/VirtualXbox;->phase:D

    .line 161
    const-wide v4, 0x3fceb851eb851eb8L    # 0.24

    cmpg-double v2, v8, v4

    if-gez v2, :cond_ff

    .line 162
    div-double/2addr v8, v4

    const-wide/high16 v4, 0x4000000000000000L    # 2.0

    mul-double/2addr v8, v4

    const-wide/high16 v4, 0x3ff0000000000000L    # 1.0

    sub-double/2addr v8, v4

    .line 163
    const-wide v4, 0x405b800000000000L    # 110.0

    mul-double/2addr v6, v4

    mul-double/2addr v6, v8

    double-to-int v2, v6

    add-int/2addr v2, v12

    .line 164
    mul-double/2addr v10, v4

    mul-double/2addr v10, v8

    double-to-int v4, v10

    add-int/2addr v12, v4

    .line 165
    or-int/lit8 v0, v0, 0x10

    .line 166
    move/from16 v17, v12

    move v12, v2

    move/from16 v2, v17

    goto :goto_100

    .line 169
    :cond_fd
    sput-wide v8, Lcom/oculus/bleremote/VirtualXbox;->phase:D

    .line 172
    :cond_ff
    move v2, v12

    :goto_100
    const/16 v4, 0xe

    invoke-static {v1, v4, v12}, Lcom/oculus/bleremote/VirtualXbox;->put16([BII)V

    .line 173
    invoke-static {v1, v3, v2}, Lcom/oculus/bleremote/VirtualXbox;->put16([BII)V

    .line 175
    const/16 v2, 0x13

    int-to-byte v0, v0

    aput-byte v0, v1, v2

    .line 176
    return-void
.end method

.method private static put16([BII)V
    .registers 4

    .line 87
    int-to-byte v0, p2

    aput-byte v0, p0, p1

    .line 88
    add-int/lit8 p1, p1, 0x1

    shr-int/lit8 p2, p2, 0x8

    int-to-byte p2, p2

    aput-byte p2, p0, p1

    .line 89
    return-void
.end method

.method private static readState(J)V
    .registers 6

    .line 38
    const/4 v0, 0x0

    :try_start_1
    new-instance v1, Ljava/io/BufferedReader;

    new-instance v2, Ljava/io/FileReader;

    const-string v3, "/data/user/0/com.oculus.os.trackingservice/virtual_xbox_state"

    invoke-direct {v2, v3}, Ljava/io/FileReader;-><init>(Ljava/lang/String;)V

    invoke-direct {v1, v2}, Ljava/io/BufferedReader;-><init>(Ljava/io/Reader;)V
    :try_end_d
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_d} :catch_65

    .line 44
    :try_start_d
    invoke-virtual {v1}, Ljava/io/BufferedReader;->readLine()Ljava/lang/String;

    move-result-object v2
    :try_end_11
    .catchall {:try_start_d .. :try_end_11} :catchall_60

    .line 46
    :try_start_11
    invoke-virtual {v1}, Ljava/io/BufferedReader;->close()V

    .line 47
    nop

    .line 49
    invoke-virtual {v2}, Ljava/lang/String;->trim()Ljava/lang/String;

    move-result-object v1

    const-string v2, "\\s+"

    invoke-virtual {v1, v2}, Ljava/lang/String;->split(Ljava/lang/String;)[Ljava/lang/String;

    move-result-object v1

    .line 51
    array-length v2, v1

    const/4 v3, 0x5

    if-eq v2, v3, :cond_24

    return-void

    .line 53
    :cond_24
    aget-object v2, v1, v0

    invoke-static {v2}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result v2

    sput v2, Lcom/oculus/bleremote/VirtualXbox;->lx:I

    .line 54
    const/4 v2, 0x1

    aget-object v3, v1, v2

    invoke-static {v3}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result v3

    sput v3, Lcom/oculus/bleremote/VirtualXbox;->ly:I

    .line 55
    const/4 v3, 0x2

    aget-object v3, v1, v3

    invoke-static {v3}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result v3

    sput v3, Lcom/oculus/bleremote/VirtualXbox;->rx:I

    .line 56
    const/4 v3, 0x3

    aget-object v3, v1, v3

    invoke-static {v3}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result v3

    sput v3, Lcom/oculus/bleremote/VirtualXbox;->ry:I

    .line 57
    const/4 v3, 0x4

    aget-object v1, v1, v3

    invoke-static {v1}, Ljava/lang/Integer;->parseInt(Ljava/lang/String;)I

    move-result v1

    sput v1, Lcom/oculus/bleremote/VirtualXbox;->buttons:I

    .line 59
    sput-wide p0, Lcom/oculus/bleremote/VirtualXbox;->lastOK:J

    .line 61
    sget-boolean v1, Lcom/oculus/bleremote/VirtualXbox;->reported:Z

    if-nez v1, :cond_5f

    .line 62
    sget-object v1, Ljava/lang/System;->err:Ljava/io/PrintStream;

    const-string v3, "VirtualXbox: state readable"

    invoke-virtual {v1, v3}, Ljava/io/PrintStream;->println(Ljava/lang/String;)V

    .line 63
    sput-boolean v2, Lcom/oculus/bleremote/VirtualXbox;->reported:Z

    .line 72
    :cond_5f
    goto :goto_7d

    .line 46
    :catchall_60
    move-exception v2

    invoke-virtual {v1}, Ljava/io/BufferedReader;->close()V

    .line 47
    throw v2
    :try_end_65
    .catch Ljava/lang/Exception; {:try_start_11 .. :try_end_65} :catch_65

    .line 66
    :catch_65
    move-exception v1

    .line 68
    sget-wide v1, Lcom/oculus/bleremote/VirtualXbox;->lastOK:J

    sub-long/2addr p0, v1

    const-wide/32 v1, 0x5f5e100

    cmp-long p0, p0, v1

    if-lez p0, :cond_7d

    .line 69
    const p0, 0x8000

    sput p0, Lcom/oculus/bleremote/VirtualXbox;->ry:I

    sput p0, Lcom/oculus/bleremote/VirtualXbox;->rx:I

    sput p0, Lcom/oculus/bleremote/VirtualXbox;->ly:I

    sput p0, Lcom/oculus/bleremote/VirtualXbox;->lx:I

    .line 70
    sput v0, Lcom/oculus/bleremote/VirtualXbox;->buttons:I

    .line 73
    :cond_7d
    :goto_7d
    return-void
.end method

.method public static reset()V
    .registers 9
    const/4 v0, 0x0
    sput-boolean v0, Lcom/oculus/bleremote/VirtualXbox;->directReady:Z

    .line 26
    const-wide/16 v0, 0x0

    sput-wide v0, Lcom/oculus/bleremote/VirtualXbox;->last:J

    .line 27
    const-wide/16 v0, 0x0

    sput-wide v0, Lcom/oculus/bleremote/VirtualXbox;->phase:D

    .line 28
    sget-object v2, Lcom/oculus/bleremote/VirtualXbox;->gravity:[D

    const/4 v3, 0x0

    aput-wide v0, v2, v3

    .line 29
    const-wide/high16 v4, 0x4060000000000000L    # 128.0

    const/4 v6, 0x1

    aput-wide v4, v2, v6

    .line 30
    const/4 v4, 0x2

    aput-wide v0, v2, v4

    .line 31
    sget-object v2, Lcom/oculus/bleremote/VirtualXbox;->magnet:[D

    const-wide/high16 v7, 0x4069000000000000L    # 200.0

    aput-wide v7, v2, v3

    .line 32
    aput-wide v0, v2, v6

    .line 33
    aput-wide v0, v2, v4

    .line 34
    return-void
.end method

.method private static rotate([DDDDD)V
    .registers 38

    .line 94
    mul-double v0, p1, p1

    mul-double v2, p3, p3

    add-double/2addr v0, v2

    mul-double v2, p5, p5

    add-double/2addr v0, v2

    invoke-static {v0, v1}, Ljava/lang/Math;->sqrt(D)D

    move-result-wide v0

    .line 95
    const-wide v2, 0x3ee4f8b588e368f1L    # 1.0E-5

    cmpg-double v2, v0, v2

    if-gez v2, :cond_16

    return-void

    .line 97
    :cond_16
    div-double v2, p1, v0

    .line 98
    div-double v4, p3, v0

    .line 99
    div-double v6, p5, v0

    .line 101
    neg-double v0, v0

    mul-double v0, v0, p7

    .line 102
    invoke-static {v0, v1}, Ljava/lang/Math;->cos(D)D

    move-result-wide v8

    .line 103
    invoke-static {v0, v1}, Ljava/lang/Math;->sin(D)D

    move-result-wide v0

    .line 105
    const/4 v10, 0x0

    aget-wide v11, p0, v10

    const/4 v13, 0x1

    aget-wide v14, p0, v13

    const/16 v16, 0x2

    aget-wide v17, p0, v16

    .line 106
    mul-double v19, v2, v11

    mul-double v21, v4, v14

    add-double v19, v19, v21

    mul-double v21, v6, v17

    add-double v19, v19, v21

    .line 108
    mul-double v21, v11, v8

    mul-double v23, v4, v17

    mul-double v25, v6, v14

    sub-double v23, v23, v25

    mul-double v23, v23, v0

    add-double v21, v21, v23

    mul-double v23, v2, v19

    const-wide/high16 v25, 0x3ff0000000000000L    # 1.0

    sub-double v25, v25, v8

    mul-double v23, v23, v25

    add-double v21, v21, v23

    aput-wide v21, p0, v10

    .line 109
    mul-double v21, v14, v8

    mul-double v23, v6, v11

    mul-double v27, v2, v17

    sub-double v23, v23, v27

    mul-double v23, v23, v0

    add-double v21, v21, v23

    mul-double v23, v4, v19

    mul-double v23, v23, v25

    add-double v21, v21, v23

    aput-wide v21, p0, v13

    .line 110
    mul-double v17, v17, v8

    mul-double/2addr v2, v14

    mul-double/2addr v4, v11

    sub-double/2addr v2, v4

    mul-double/2addr v2, v0

    add-double v17, v17, v2

    mul-double v6, v6, v19

    mul-double v6, v6, v25

    add-double v17, v17, v6

    aput-wide v17, p0, v16

    .line 111
    return-void
.end method


.method private static native readHeadPose(J)[F
.end method


.method public static probe(J)V
    .locals 5

    sget v0, Lcom/oculus/bleremote/VirtualXbox;->probeStatus:I

    if-ltz v0, :done

    :try_start
    if-gtz v0, :publish

    const-string v0, "/data/user/0/com.oculus.os.trackingservice/libvirtualpose-v6.so"

    invoke-static {v0}, Ljava/lang/System;->load(Ljava/lang/String;)V

    const/4 v0, 0x1

    sput v0, Lcom/oculus/bleremote/VirtualXbox;->probeStatus:I

    :publish
    sget v0, Lcom/oculus/bleremote/VirtualXbox;->lx:I
    sget v1, Lcom/oculus/bleremote/VirtualXbox;->ly:I
    sget v2, Lcom/oculus/bleremote/VirtualXbox;->buttons:I

    invoke-static {p0, p1, v0, v1, v2}, Lcom/oculus/bleremote/VirtualXbox;->applyPose(JIII)Z

    move-result v3
    sput-boolean v3, Lcom/oculus/bleremote/VirtualXbox;->directReady:Z

    :try_end
    .catch Ljava/lang/Throwable; {:try_start .. :try_end} :error

    goto :done

    :error
    move-exception v2

    const/4 v0, -0x1
    sput v0, Lcom/oculus/bleremote/VirtualXbox;->probeStatus:I

    const-string v0, "VirtualPose"
    const-string v1, "Stable failed"

    invoke-static {v0, v1, v2}, Landroid/util/Log;->e(Ljava/lang/String;Ljava/lang/String;Ljava/lang/Throwable;)I

    :done
    return-void
.end method



.method private static native applyPose(JIII)Z
.end method

.method public static neutralize([B[B)V
    .locals 3

    const/4 v0, 0x2
    const/16 v1, 0x14
    const/4 v2, 0x0

    invoke-static {p0, v0, v1, v2}, Ljava/util/Arrays;->fill([BIIB)V

    const/16 v1, 0xe

    invoke-static {p1, v0, v1, v2}, Ljava/util/Arrays;->fill([BIIB)V

    const/4 v0, 0x4
    const/16 v1, -0x80

    aput-byte v1, p1, v0

    const/16 v0, 0x8
    const/16 v1, -0x38

    aput-byte v1, p1, v0

    return-void
.end method


.method public static isDirectReady()Z
    .locals 1

    sget-boolean v0, Lcom/oculus/bleremote/VirtualXbox;->directReady:Z

    return v0
.end method
