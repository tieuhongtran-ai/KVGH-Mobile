.class Lcom/chipop/kiemvongoffline/LaunchFlow;
.super Ljava/lang/Object;
.source "LaunchFlow.java"

# interfaces
.implements Ljava/lang/Runnable;


# annotations
.annotation system Ldalvik/annotation/MemberClasses;
    value = {
        Lcom/chipop/kiemvongoffline/LaunchFlow$Meter;,
        Lcom/chipop/kiemvongoffline/LaunchFlow$Env;,
        Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;,
        Lcom/chipop/kiemvongoffline/LaunchFlow$Release;,
        Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;
    }
.end annotation


# instance fields
.field autoBytes:J

.field private final cmds:Ljava/util/concurrent/LinkedBlockingQueue;
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "Ljava/util/concurrent/LinkedBlockingQueue<",
            "Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;",
            ">;"
        }
    .end annotation
.end field

.field private deep:Z

.field private final env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

.field private volatile launched:Z

.field private meteredOk:Z

.field private note:Ljava/lang/String;

.field openWaitMs:J

.field private volatile repairAsked:Z

.field retryMs:J

.field private retryNew:Z

.field private rolledBack:Z

.field private serverTried:Z

.field private final store:Lcom/chipop/kiemvongoffline/ChainStore;

.field private volatile ui:Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;


# direct methods
.method public static synthetic $r8$lambda$MG2_Ozuf2slV0fqNSSa4E_Qdoj0(Lcom/chipop/kiemvongoffline/LaunchFlow;Ljava/lang/String;JJ)V
    .locals 0

    invoke-direct/range {p0 .. p5}, Lcom/chipop/kiemvongoffline/LaunchFlow;->checking(Ljava/lang/String;JJ)V

    return-void
.end method

.method static bridge synthetic -$$Nest$fgetenv(Lcom/chipop/kiemvongoffline/LaunchFlow;)Lcom/chipop/kiemvongoffline/LaunchFlow$Env;
    .locals 0

    iget-object p0, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    return-object p0
.end method

.method static bridge synthetic -$$Nest$fgetnote(Lcom/chipop/kiemvongoffline/LaunchFlow;)Ljava/lang/String;
    .locals 0

    iget-object p0, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->note:Ljava/lang/String;

    return-object p0
.end method

.method static bridge synthetic -$$Nest$mshow(Lcom/chipop/kiemvongoffline/LaunchFlow;Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;)V
    .locals 0

    invoke-direct {p0, p1}, Lcom/chipop/kiemvongoffline/LaunchFlow;->show(Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;)V

    return-void
.end method

.method constructor <init>(Lcom/chipop/kiemvongoffline/LaunchFlow$Env;Lcom/chipop/kiemvongoffline/ChainStore;)V
    .locals 2

    .line 122
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V

    .line 109
    const-wide/32 v0, 0x1e00000

    iput-wide v0, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->autoBytes:J

    .line 111
    const-wide/16 v0, 0x1f40

    iput-wide v0, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->openWaitMs:J

    .line 112
    const-wide/16 v0, 0x4e20

    iput-wide v0, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->retryMs:J

    .line 116
    new-instance v0, Ljava/util/concurrent/LinkedBlockingQueue;

    const/16 v1, 0x40

    invoke-direct {v0, v1}, Ljava/util/concurrent/LinkedBlockingQueue;-><init>(I)V

    iput-object v0, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->cmds:Ljava/util/concurrent/LinkedBlockingQueue;

    .line 120
    const-string v0, ""

    iput-object v0, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->note:Ljava/lang/String;

    .line 123
    iput-object p1, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    .line 124
    iput-object p2, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    .line 125
    return-void
.end method

.method private apply(Lcom/chipop/kiemvongoffline/ChainManifest;[BLcom/chipop/kiemvongoffline/LaunchFlow$Release;)V
    .locals 10
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 287
    iget-object v0, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    invoke-virtual {v0}, Lcom/chipop/kiemvongoffline/ChainStore;->settle()Z

    .line 288
    nop

    .line 289
    const/4 v0, -0x1

    const-string v1, ""

    const/4 v2, 0x0

    if-eqz p3, :cond_1

    .line 290
    iget v3, p3, Lcom/chipop/kiemvongoffline/LaunchFlow$Release;->build:I

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, "code/kvgh_patch_"

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4, v3}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, ".kvghp"

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    iget v5, p3, Lcom/chipop/kiemvongoffline/LaunchFlow$Release;->build:I

    iget-wide v6, p3, Lcom/chipop/kiemvongoffline/LaunchFlow$Release;->codeSize:J

    iget-object v8, p3, Lcom/chipop/kiemvongoffline/LaunchFlow$Release;->codeSha:Ljava/lang/String;

    iget-object v3, p3, Lcom/chipop/kiemvongoffline/LaunchFlow$Release;->codeUrl:Ljava/lang/String;

    iget-object v9, p3, Lcom/chipop/kiemvongoffline/LaunchFlow$Release;->codeFallback:Ljava/lang/String;

    filled-new-array {v3, v9}, [Ljava/lang/String;

    move-result-object v9

    invoke-static/range {v4 .. v9}, Lcom/chipop/kiemvongoffline/ChainManifest;->single(Ljava/lang/String;IJLjava/lang/String;[Ljava/lang/String;)Lcom/chipop/kiemvongoffline/ChainManifest;

    move-result-object v3

    .line 291
    new-instance v4, Lcom/chipop/kiemvongoffline/LaunchFlow$Meter;

    iget-object v5, p3, Lcom/chipop/kiemvongoffline/LaunchFlow$Release;->version:Ljava/lang/String;

    iget v6, p3, Lcom/chipop/kiemvongoffline/LaunchFlow$Release;->build:I

    new-instance v7, Ljava/lang/StringBuilder;

    invoke-direct {v7}, Ljava/lang/StringBuilder;-><init>()V

    const-string v8, "B\u1ea3n v\u00e1 "

    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v7, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    const-string v7, " #"

    invoke-virtual {v5, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v5

    invoke-direct {v4, p0, v5}, Lcom/chipop/kiemvongoffline/LaunchFlow$Meter;-><init>(Lcom/chipop/kiemvongoffline/LaunchFlow;Ljava/lang/String;)V

    invoke-virtual {p0, v4}, Lcom/chipop/kiemvongoffline/LaunchFlow;->downloader(Lcom/chipop/kiemvongoffline/ChainDownloader$Listener;)Lcom/chipop/kiemvongoffline/ChainDownloader;

    move-result-object v4

    .line 292
    iget-object v5, v3, Lcom/chipop/kiemvongoffline/ChainManifest;->links:Ljava/util/List;

    invoke-interface {v5, v2}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v5

    check-cast v5, Lcom/chipop/kiemvongoffline/ChainManifest$Link;

    iget-object v5, v5, Lcom/chipop/kiemvongoffline/ChainManifest$Link;->files:Ljava/util/List;

    invoke-virtual {v4, v3, v5}, Lcom/chipop/kiemvongoffline/ChainDownloader;->fetch(Lcom/chipop/kiemvongoffline/ChainManifest;Ljava/util/List;)V

    .line 293
    const-string v5, "\u0110ang ki\u1ec3m b\u1ea3n v\u00e1"

    invoke-direct {p0, v5, v1, v0}, Lcom/chipop/kiemvongoffline/LaunchFlow;->work(Ljava/lang/String;Ljava/lang/String;I)V

    .line 294
    new-instance v5, Ljava/io/File;

    iget-object v6, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    iget-object v6, v6, Lcom/chipop/kiemvongoffline/ChainStore;->stageInt:Ljava/io/File;

    iget v7, p3, Lcom/chipop/kiemvongoffline/LaunchFlow$Release;->build:I

    new-instance v8, Ljava/lang/StringBuilder;

    invoke-direct {v8}, Ljava/lang/StringBuilder;-><init>()V

    const-string v9, "code_patch_"

    invoke-virtual {v8, v9}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v8

    invoke-virtual {v8, v7}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v7

    const-string v8, ".zip"

    invoke-virtual {v7, v8}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v7

    invoke-virtual {v7}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v7

    invoke-direct {v5, v6, v7}, Ljava/io/File;-><init>(Ljava/io/File;Ljava/lang/String;)V

    iget-object v3, v3, Lcom/chipop/kiemvongoffline/ChainManifest;->links:Ljava/util/List;

    invoke-interface {v3, v2}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Lcom/chipop/kiemvongoffline/ChainManifest$Link;

    iget-object v3, v3, Lcom/chipop/kiemvongoffline/ChainManifest$Link;->files:Ljava/util/List;

    invoke-interface {v3, v2}, Ljava/util/List;->get(I)Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Lcom/chipop/kiemvongoffline/ChainManifest$Entry;

    invoke-virtual {v4, v3}, Lcom/chipop/kiemvongoffline/ChainDownloader;->staged(Lcom/chipop/kiemvongoffline/ChainManifest$Entry;)Ljava/io/File;

    move-result-object v3

    .line 295
    iget-object v4, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    iget-object v6, p3, Lcom/chipop/kiemvongoffline/LaunchFlow$Release;->codeSha:Ljava/lang/String;

    invoke-interface {v4, v3, v6, v5}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->decryptPatch(Ljava/io/File;Ljava/lang/String;Ljava/io/File;)Z

    move-result v4

    if-eqz v4, :cond_0

    .line 299
    new-instance v3, Lcom/chipop/kiemvongoffline/ChainStore$Code;

    iget v4, p3, Lcom/chipop/kiemvongoffline/LaunchFlow$Release;->build:I

    iget-object v6, p3, Lcom/chipop/kiemvongoffline/LaunchFlow$Release;->version:Ljava/lang/String;

    iget-object p3, p3, Lcom/chipop/kiemvongoffline/LaunchFlow$Release;->requiresKey:Ljava/lang/String;

    invoke-direct {v3, v4, v6, p3, v5}, Lcom/chipop/kiemvongoffline/ChainStore$Code;-><init>(ILjava/lang/String;Ljava/lang/String;Ljava/io/File;)V

    goto :goto_0

    .line 296
    :cond_0
    invoke-virtual {v3}, Ljava/io/File;->delete()Z

    .line 297
    new-instance p1, Lcom/chipop/kiemvongoffline/ChainException;

    sget-object p2, Lcom/chipop/kiemvongoffline/ChainException$Kind;->CORRUPT:Lcom/chipop/kiemvongoffline/ChainException$Kind;

    const-string p3, "B\u1ea3n v\u00e1 kh\u00f4ng \u0111\u00fang ch\u1eef k\u00fd"

    invoke-direct {p1, p2, p3}, Lcom/chipop/kiemvongoffline/ChainException;-><init>(Lcom/chipop/kiemvongoffline/ChainException$Kind;Ljava/lang/String;)V

    throw p1

    .line 289
    :cond_1
    const/4 v3, 0x0

    .line 301
    :goto_0
    if-eqz p1, :cond_2

    move-object p3, p1

    goto :goto_1

    :cond_2
    iget-object p3, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    invoke-virtual {p3}, Lcom/chipop/kiemvongoffline/ChainStore;->installedChain()Lcom/chipop/kiemvongoffline/ChainManifest;

    move-result-object p3

    .line 302
    :goto_1
    if-eqz p3, :cond_4

    .line 303
    iget-object v4, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    if-eqz v3, :cond_3

    move-object v5, v3

    goto :goto_2

    :cond_3
    iget-object v5, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    invoke-virtual {v5}, Lcom/chipop/kiemvongoffline/ChainStore;->currentCode()Lcom/chipop/kiemvongoffline/ChainStore$Code;

    move-result-object v5

    :goto_2
    new-instance v6, Lcom/chipop/kiemvongoffline/LaunchFlow$$ExternalSyntheticLambda0;

    invoke-direct {v6, p0}, Lcom/chipop/kiemvongoffline/LaunchFlow$$ExternalSyntheticLambda0;-><init>(Lcom/chipop/kiemvongoffline/LaunchFlow;)V

    invoke-virtual {v4, p3, v5, v2, v6}, Lcom/chipop/kiemvongoffline/ChainStore;->missing(Lcom/chipop/kiemvongoffline/ChainManifest;Lcom/chipop/kiemvongoffline/ChainStore$Code;ZLcom/chipop/kiemvongoffline/ChainStore$Progress;)Ljava/util/List;

    move-result-object v2

    .line 304
    invoke-direct {p0, p3, v2}, Lcom/chipop/kiemvongoffline/LaunchFlow;->download(Lcom/chipop/kiemvongoffline/ChainManifest;Ljava/util/List;)V

    .line 306
    :cond_4
    const-string p3, "\u0110ang \u0111\u1ed5i sang b\u1ea3n m\u1edbi"

    invoke-direct {p0, p3, v1, v0}, Lcom/chipop/kiemvongoffline/LaunchFlow;->work(Ljava/lang/String;Ljava/lang/String;I)V

    .line 307
    invoke-direct {p0, p1, p2, v3}, Lcom/chipop/kiemvongoffline/LaunchFlow;->commit(Lcom/chipop/kiemvongoffline/ChainManifest;[BLcom/chipop/kiemvongoffline/ChainStore$Code;)V

    .line 308
    return-void
.end method

.method private askNewApp()V
    .locals 10
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/InterruptedException;
        }
    .end annotation

    .line 422
    nop

    :goto_0
    new-instance v0, Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;

    sget-object v5, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->STORE:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    const/4 v8, 0x0

    iget-object v9, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->note:Ljava/lang/String;

    const-string v1, "C\u1ea7n c\u1eadp nh\u1eadt app tr\u00ean CH Play"

    const-string v2, "B\u1ea3n n\u00e0y kh\u00f4ng c\u00f2n d\u00f9ng \u0111\u01b0\u1ee3c. C\u1eadp nh\u1eadt xong nh\u00e2n v\u1eadt v\u1eabn gi\u1eef nguy\u00ean."

    const/4 v3, -0x1

    const-string v4, "M\u1ede CH PLAY"

    const/4 v6, 0x0

    const/4 v7, 0x0

    invoke-direct/range {v0 .. v9}, Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;-><init>(Ljava/lang/String;Ljava/lang/String;ILjava/lang/String;Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;Ljava/lang/String;Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;ZLjava/lang/String;)V

    invoke-direct {p0, v0}, Lcom/chipop/kiemvongoffline/LaunchFlow;->show(Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;)V

    .line 423
    const/4 v0, 0x1

    new-array v0, v0, [Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    const/4 v1, 0x0

    sget-object v2, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->STORE:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    aput-object v2, v0, v1

    invoke-direct {p0, v0}, Lcom/chipop/kiemvongoffline/LaunchFlow;->await([Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;)Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    .line 424
    iget-object v0, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v0}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->openStorePage()V

    goto :goto_0
.end method

.method private askUpdate(Lcom/chipop/kiemvongoffline/LaunchFlow$Release;J)Z
    .locals 10
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/InterruptedException;
        }
    .end annotation

    .line 416
    new-instance v0, Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;

    iget-object v1, p1, Lcom/chipop/kiemvongoffline/LaunchFlow$Release;->version:Ljava/lang/String;

    iget v2, p1, Lcom/chipop/kiemvongoffline/LaunchFlow$Release;->build:I

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "C\u00f3 b\u1ea3n m\u1edbi "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    const-string v3, " #"

    invoke-virtual {v1, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(I)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    iget-object v2, p1, Lcom/chipop/kiemvongoffline/LaunchFlow$Release;->notes:Ljava/lang/String;

    invoke-static {p2, p3}, Lcom/chipop/kiemvongoffline/LaunchFlow;->size(J)Ljava/lang/String;

    move-result-object p1

    new-instance p2, Ljava/lang/StringBuilder;

    invoke-direct {p2}, Ljava/lang/StringBuilder;-><init>()V

    const-string p3, "C\u1eacP NH\u1eacT NGAY ("

    invoke-virtual {p2, p3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p2

    invoke-virtual {p2, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    const-string p2, ")"

    invoke-virtual {p1, p2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p1

    invoke-virtual {p1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v4

    sget-object v5, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->GO:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    sget-object v7, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->LATER:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    const/4 v8, 0x0

    iget-object v9, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->note:Ljava/lang/String;

    const/4 v3, -0x1

    const-string v6, "CH\u01a0I TR\u01af\u1edaC"

    invoke-direct/range {v0 .. v9}, Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;-><init>(Ljava/lang/String;Ljava/lang/String;ILjava/lang/String;Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;Ljava/lang/String;Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;ZLjava/lang/String;)V

    invoke-direct {p0, v0}, Lcom/chipop/kiemvongoffline/LaunchFlow;->show(Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;)V

    .line 417
    const/4 p1, 0x2

    new-array p1, p1, [Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    sget-object p2, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->GO:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    const/4 p3, 0x0

    aput-object p2, p1, p3

    sget-object p2, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->LATER:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    const/4 v0, 0x1

    aput-object p2, p1, v0

    invoke-direct {p0, p1}, Lcom/chipop/kiemvongoffline/LaunchFlow;->await([Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;)Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    move-result-object p1

    sget-object p2, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->GO:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    if-ne p1, p2, :cond_0

    move p3, v0

    :cond_0
    return p3
.end method

.method private varargs await(J[Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;)Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;
    .locals 7
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/InterruptedException;
        }
    .end annotation

    .line 475
    invoke-static {p3}, Ljava/util/Arrays;->asList([Ljava/lang/Object;)Ljava/util/List;

    move-result-object p3

    .line 476
    iget-object v0, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->cmds:Ljava/util/concurrent/LinkedBlockingQueue;

    invoke-virtual {v0}, Ljava/util/concurrent/LinkedBlockingQueue;->clear()V

    .line 477
    const/4 v0, 0x1

    new-array v0, v0, [Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    const/4 v1, 0x0

    sget-object v2, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->RESUMED:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    aput-object v2, v0, v1

    invoke-static {v0}, Ljava/util/Arrays;->asList([Ljava/lang/Object;)Ljava/util/List;

    move-result-object v0

    invoke-interface {p3, v0}, Ljava/util/List;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-eqz v0, :cond_0

    iget-object v0, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v0}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->resumed()Z

    move-result v0

    if-eqz v0, :cond_0

    iget-boolean v0, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->launched:Z

    if-nez v0, :cond_0

    sget-object p1, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->RESUMED:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    return-object p1

    .line 478
    :cond_0
    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v0

    add-long/2addr v0, p1

    .line 480
    :goto_0
    const-wide/16 v2, 0x0

    cmp-long v2, p1, v2

    if-gtz v2, :cond_1

    iget-object v2, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->cmds:Ljava/util/concurrent/LinkedBlockingQueue;

    invoke-virtual {v2}, Ljava/util/concurrent/LinkedBlockingQueue;->take()Ljava/lang/Object;

    move-result-object v2

    goto :goto_1

    :cond_1
    iget-object v2, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->cmds:Ljava/util/concurrent/LinkedBlockingQueue;

    invoke-static {}, Ljava/lang/System;->currentTimeMillis()J

    move-result-wide v3

    sub-long v3, v0, v3

    const-wide/16 v5, 0x1

    invoke-static {v5, v6, v3, v4}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v3

    sget-object v5, Ljava/util/concurrent/TimeUnit;->MILLISECONDS:Ljava/util/concurrent/TimeUnit;

    invoke-virtual {v2, v3, v4, v5}, Ljava/util/concurrent/LinkedBlockingQueue;->poll(JLjava/util/concurrent/TimeUnit;)Ljava/lang/Object;

    move-result-object v2

    :goto_1
    check-cast v2, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    .line 481
    if-eqz v2, :cond_3

    invoke-interface {p3, v2}, Ljava/util/List;->contains(Ljava/lang/Object;)Z

    move-result v3

    if-eqz v3, :cond_2

    goto :goto_2

    .line 482
    :cond_2
    goto :goto_0

    .line 481
    :cond_3
    :goto_2
    return-object v2
.end method

.method private varargs await([Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;)Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;
    .locals 2
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/InterruptedException;
        }
    .end annotation

    .line 470
    const-wide/16 v0, 0x0

    invoke-direct {p0, v0, v1, p1}, Lcom/chipop/kiemvongoffline/LaunchFlow;->await(J[Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;)Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    move-result-object p1

    return-object p1
.end method

.method private checking(Ljava/lang/String;JJ)V
    .locals 10

    .line 495
    new-instance v0, Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;

    const-wide/16 v1, 0x0

    cmp-long v1, p4, v1

    if-lez v1, :cond_0

    invoke-static {p2, p3}, Lcom/chipop/kiemvongoffline/LaunchFlow;->size(J)Ljava/lang/String;

    move-result-object v2

    invoke-static {p4, p5}, Lcom/chipop/kiemvongoffline/LaunchFlow;->size(J)Ljava/lang/String;

    move-result-object v3

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v4, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    const-string v4, " / "

    invoke-virtual {v2, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    goto :goto_0

    :cond_0
    const-string v2, ""

    :goto_0
    if-lez v1, :cond_1

    const-wide/16 v3, 0x64

    mul-long/2addr p2, v3

    div-long/2addr p2, p4

    long-to-int p2, p2

    goto :goto_1

    :cond_1
    const/4 p2, -0x1

    :goto_1
    move v3, p2

    const/4 v8, 0x0

    iget-object v9, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->note:Ljava/lang/String;

    const-string v4, "\u0110ANG KI\u1ec2M D\u1eee LI\u1ec6U"

    const/4 v5, 0x0

    const/4 v6, 0x0

    const/4 v7, 0x0

    move-object v1, p1

    invoke-direct/range {v0 .. v9}, Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;-><init>(Ljava/lang/String;Ljava/lang/String;ILjava/lang/String;Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;Ljava/lang/String;Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;ZLjava/lang/String;)V

    invoke-direct {p0, v0}, Lcom/chipop/kiemvongoffline/LaunchFlow;->show(Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;)V

    .line 496
    return-void
.end method

.method private commit(Lcom/chipop/kiemvongoffline/ChainManifest;[BLcom/chipop/kiemvongoffline/ChainStore$Code;)V
    .locals 1
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;,
            Lcom/chipop/kiemvongoffline/ChainException;
        }
    .end annotation

    .line 311
    iget-object v0, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    invoke-virtual {v0, p1, p2, p3}, Lcom/chipop/kiemvongoffline/ChainStore;->commit(Lcom/chipop/kiemvongoffline/ChainManifest;[BLcom/chipop/kiemvongoffline/ChainStore$Code;)V

    .line 312
    iget-object p1, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    invoke-virtual {p1}, Lcom/chipop/kiemvongoffline/ChainStore;->installedChain()Lcom/chipop/kiemvongoffline/ChainManifest;

    move-result-object p1

    .line 313
    if-eqz p1, :cond_0

    .line 314
    iget-object p2, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    invoke-virtual {p2, p1}, Lcom/chipop/kiemvongoffline/ChainStore;->cleanStale(Lcom/chipop/kiemvongoffline/ChainManifest;)I

    .line 315
    iget-object p2, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    const/4 p3, 0x1

    new-array p3, p3, [Lcom/chipop/kiemvongoffline/ChainManifest;

    const/4 v0, 0x0

    aput-object p1, p3, v0

    invoke-static {p3}, Ljava/util/Arrays;->asList([Ljava/lang/Object;)Ljava/util/List;

    move-result-object p1

    invoke-virtual {p2, p1}, Lcom/chipop/kiemvongoffline/ChainStore;->cleanStage(Ljava/util/List;)V

    .line 317
    :cond_0
    return-void
.end method

.method private download(Lcom/chipop/kiemvongoffline/ChainManifest;Ljava/util/List;)V
    .locals 17
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Lcom/chipop/kiemvongoffline/ChainManifest;",
            "Ljava/util/List<",
            "Lcom/chipop/kiemvongoffline/ChainManifest$Entry;",
            ">;)V"
        }
    .end annotation

    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 320
    move-object/from16 v1, p0

    move-object/from16 v2, p2

    invoke-interface {v2}, Ljava/util/List;->isEmpty()Z

    move-result v0

    if-eqz v0, :cond_0

    return-void

    .line 322
    :cond_0
    :goto_0
    invoke-direct {v1, v2}, Lcom/chipop/kiemvongoffline/LaunchFlow;->remaining(Ljava/util/List;)J

    move-result-wide v3

    .line 323
    iget-wide v5, v1, Lcom/chipop/kiemvongoffline/LaunchFlow;->autoBytes:J

    cmp-long v0, v3, v5

    const/4 v5, 0x0

    const/4 v6, 0x1

    if-ltz v0, :cond_1

    iget-object v0, v1, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v0}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->metered()Z

    move-result v0

    if-eqz v0, :cond_1

    iget-boolean v0, v1, Lcom/chipop/kiemvongoffline/LaunchFlow;->meteredOk:Z

    if-nez v0, :cond_1

    .line 324
    new-instance v7, Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;

    invoke-static {v3, v4}, Lcom/chipop/kiemvongoffline/LaunchFlow;->size(J)Ljava/lang/String;

    move-result-object v0

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "T\u1ea3i "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v3, " b\u1eb1ng m\u1ea1ng di \u0111\u1ed9ng?"

    invoke-virtual {v0, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v8

    sget-object v12, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->GO:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    const/4 v15, 0x0

    const-string v16, "C\u00f3 Wi-Fi l\u00e0 t\u1ef1 t\u1ea3i ti\u1ebfp."

    const-string v9, "N\u00ean d\u00f9ng Wi-Fi. Tho\u00e1t ra gi\u1eefa ch\u1eebng kh\u00f4ng m\u1ea5t ph\u1ea7n \u0111\u00e3 t\u1ea3i."

    const/4 v10, -0x1

    const-string v11, "T\u1ea2I B\u1eb0NG 4G"

    const/4 v13, 0x0

    const/4 v14, 0x0

    invoke-direct/range {v7 .. v16}, Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;-><init>(Ljava/lang/String;Ljava/lang/String;ILjava/lang/String;Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;Ljava/lang/String;Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;ZLjava/lang/String;)V

    invoke-direct {v1, v7}, Lcom/chipop/kiemvongoffline/LaunchFlow;->show(Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;)V

    .line 326
    const/4 v0, 0x3

    new-array v0, v0, [Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    sget-object v3, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->GO:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    aput-object v3, v0, v5

    sget-object v3, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->NETWORK:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    aput-object v3, v0, v6

    const/4 v3, 0x2

    sget-object v4, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->RESUMED:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    aput-object v4, v0, v3

    invoke-direct {v1, v0}, Lcom/chipop/kiemvongoffline/LaunchFlow;->await([Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;)Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    move-result-object v0

    .line 327
    sget-object v3, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->GO:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    if-ne v0, v3, :cond_0

    iput-boolean v6, v1, Lcom/chipop/kiemvongoffline/LaunchFlow;->meteredOk:Z

    goto :goto_0

    .line 330
    :cond_1
    new-instance v7, Lcom/chipop/kiemvongoffline/LaunchFlow$Meter;

    const/4 v0, 0x0

    invoke-direct {v7, v1, v0}, Lcom/chipop/kiemvongoffline/LaunchFlow$Meter;-><init>(Lcom/chipop/kiemvongoffline/LaunchFlow;Ljava/lang/String;)V

    .line 331
    iget-wide v8, v1, Lcom/chipop/kiemvongoffline/LaunchFlow;->autoBytes:J

    cmp-long v0, v3, v8

    if-ltz v0, :cond_2

    iget-boolean v0, v1, Lcom/chipop/kiemvongoffline/LaunchFlow;->meteredOk:Z

    if-nez v0, :cond_2

    move v5, v6

    :cond_2
    iput-boolean v5, v7, Lcom/chipop/kiemvongoffline/LaunchFlow$Meter;->wifiOnly:Z

    .line 333
    :try_start_0
    invoke-virtual {v1, v7}, Lcom/chipop/kiemvongoffline/LaunchFlow;->downloader(Lcom/chipop/kiemvongoffline/ChainDownloader$Listener;)Lcom/chipop/kiemvongoffline/ChainDownloader;

    move-result-object v0
    :try_end_0
    .catch Ljava/lang/InterruptedException; {:try_start_0 .. :try_end_0} :catch_1

    move-object/from16 v3, p1

    :try_start_1
    invoke-virtual {v0, v3, v2}, Lcom/chipop/kiemvongoffline/ChainDownloader;->fetch(Lcom/chipop/kiemvongoffline/ChainManifest;Ljava/util/List;)V
    :try_end_1
    .catch Ljava/lang/InterruptedException; {:try_start_1 .. :try_end_1} :catch_0

    .line 334
    return-void

    .line 335
    :catch_0
    move-exception v0

    goto :goto_1

    :catch_1
    move-exception v0

    move-object/from16 v3, p1

    .line 336
    :goto_1
    iget-boolean v4, v7, Lcom/chipop/kiemvongoffline/LaunchFlow$Meter;->wifiLost:Z

    if-eqz v4, :cond_3

    .line 338
    goto/16 :goto_0

    .line 336
    :cond_3
    throw v0
.end method

.method static eta(J)Ljava/lang/String;
    .locals 6

    .line 547
    const-wide/16 v0, 0x3c

    cmp-long v2, p0, v0

    if-gez v2, :cond_0

    const-string p0, "s\u1eafp xong"

    return-object p0

    .line 548
    :cond_0
    const-wide/16 v2, 0xe10

    cmp-long v4, p0, v2

    const-string v5, "c\u00f2n kho\u1ea3ng "

    if-gez v4, :cond_1

    const-wide/16 v2, 0x3b

    add-long/2addr p0, v2

    div-long/2addr p0, v0

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p0, p1}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string p1, " ph\u00fat"

    goto :goto_0

    :cond_1
    const-wide/16 v0, 0x708

    add-long/2addr p0, v0

    div-long/2addr p0, v2

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0, p0, p1}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string p1, " gi\u1edd"

    :goto_0
    invoke-virtual {p0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private latest()Lcom/chipop/kiemvongoffline/LaunchFlow$Release;
    .locals 4

    .line 269
    const-string v0, ""

    const/4 v1, -0x1

    const-string v2, "\u0110ang xem c\u00f3 b\u1ea3n m\u1edbi kh\u00f4ng"

    invoke-direct {p0, v2, v0, v1}, Lcom/chipop/kiemvongoffline/LaunchFlow;->work(Ljava/lang/String;Ljava/lang/String;I)V

    .line 271
    :try_start_0
    iget-object v0, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v0}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->latest()Lcom/chipop/kiemvongoffline/LaunchFlow$Release;

    move-result-object v0
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_0

    return-object v0

    .line 272
    :catch_0
    move-exception v0

    .line 273
    iget-object v1, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-virtual {v0}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object v0

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "kh\u00f4ng h\u1ecfi \u0111\u01b0\u1ee3c b\u1ea3n m\u1edbi: "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-interface {v1, v0}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->log(Ljava/lang/String;)V

    .line 274
    const/4 v0, 0x0

    return-object v0
.end method

.method private onError(Lcom/chipop/kiemvongoffline/ChainException;)Z
    .locals 17

    .line 431
    move-object/from16 v1, p0

    move-object/from16 v0, p1

    new-instance v2, Ljava/util/ArrayList;

    const/4 v3, 0x2

    new-array v3, v3, [Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    sget-object v4, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->GO:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    const/4 v5, 0x0

    aput-object v4, v3, v5

    sget-object v4, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->REPAIR:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    const/4 v6, 0x1

    aput-object v4, v3, v6

    invoke-static {v3}, Ljava/util/Arrays;->asList([Ljava/lang/Object;)Ljava/util/List;

    move-result-object v3

    invoke-direct {v2, v3}, Ljava/util/ArrayList;-><init>(Ljava/util/Collection;)V

    .line 432
    sget-object v3, Lcom/chipop/kiemvongoffline/LaunchFlow$1;->$SwitchMap$com$chipop$kiemvongoffline$ChainException$Kind:[I

    iget-object v4, v0, Lcom/chipop/kiemvongoffline/ChainException;->kind:Lcom/chipop/kiemvongoffline/ChainException$Kind;

    invoke-virtual {v4}, Lcom/chipop/kiemvongoffline/ChainException$Kind;->ordinal()I

    move-result v4

    aget v3, v3, v4

    packed-switch v3, :pswitch_data_0

    .line 450
    nop

    .line 451
    invoke-virtual {v0}, Lcom/chipop/kiemvongoffline/ChainException;->getMessage()Ljava/lang/String;

    move-result-object v3

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v4, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, ". B\u1ea5m S\u1eecA D\u1eee LI\u1ec6U \u0111\u1ec3 ki\u1ec3m v\u00e0 t\u1ea3i l\u1ea1i \u0111\u00fang ph\u1ea7n h\u1ecfng, nh\u00e2n v\u1eadt kh\u00f4ng b\u1ecb \u0111\u1ee5ng t\u1edbi."

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    const-string v4, "D\u1eef li\u1ec7u game c\u00f3 l\u1ed7i"

    move-object v9, v3

    move-object v8, v4

    goto :goto_0

    .line 445
    :pswitch_0
    nop

    .line 446
    const-wide/32 v3, 0x100000

    iget-wide v7, v0, Lcom/chipop/kiemvongoffline/ChainException;->needBytes:J

    invoke-static {v3, v4, v7, v8}, Ljava/lang/Math;->max(JJ)J

    move-result-wide v3

    invoke-static {v3, v4}, Lcom/chipop/kiemvongoffline/LaunchFlow;->size(J)Ljava/lang/String;

    move-result-object v3

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v7, "C\u1ea7n d\u1ecdn th\u00eam "

    invoke-virtual {v4, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, " r\u1ed3i quay l\u1ea1i, game t\u1ef1 t\u1ea3i ti\u1ebfp."

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    .line 447
    sget-object v4, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->RESUMED:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    invoke-interface {v2, v4}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    .line 448
    const-string v4, "M\u00e1y kh\u00f4ng \u0111\u1ee7 b\u1ed9 nh\u1edb tr\u1ed1ng"

    move-object v9, v3

    move-object v8, v4

    goto :goto_0

    .line 440
    :pswitch_1
    nop

    .line 441
    invoke-virtual {v0}, Lcom/chipop/kiemvongoffline/ChainException;->getMessage()Ljava/lang/String;

    move-result-object v3

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v4, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    const-string v4, ". Ph\u1ea7n \u0111\u00e3 t\u1ea3i c\u00f2n nguy\u00ean, ch\u1edd v\u00e0i ph\u00fat r\u1ed3i b\u1ea5m TH\u1eec L\u1ea0I."

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    .line 442
    sget-object v4, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->NETWORK:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    invoke-interface {v2, v4}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    .line 443
    const-string v4, "M\u00e1y ch\u1ee7 t\u1ea3i \u0111ang b\u1eadn"

    move-object v9, v3

    move-object v8, v4

    goto :goto_0

    .line 434
    :pswitch_2
    nop

    .line 435
    nop

    .line 436
    sget-object v3, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->NETWORK:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    invoke-interface {v2, v3}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    .line 437
    sget-object v3, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->RESUMED:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    invoke-interface {v2, v3}, Ljava/util/List;->add(Ljava/lang/Object;)Z

    .line 438
    const-string v4, "M\u1ea1ng \u0111ang gi\u00e1n \u0111o\u1ea1n"

    const-string v3, "C\u00f3 m\u1ea1ng l\u1ea1i l\u00e0 t\u1ef1 t\u1ea3i ti\u1ebfp, ph\u1ea7n \u0111\u00e3 t\u1ea3i c\u00f2n nguy\u00ean."

    move-object v9, v3

    move-object v8, v4

    .line 453
    :goto_0
    new-instance v7, Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;

    sget-object v12, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->GO:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    const/4 v15, 0x1

    iget-object v3, v1, Lcom/chipop/kiemvongoffline/LaunchFlow;->note:Ljava/lang/String;

    const/4 v10, -0x1

    const-string v11, "TH\u1eec L\u1ea0I"

    const/4 v13, 0x0

    const/4 v14, 0x0

    move-object/from16 v16, v3

    invoke-direct/range {v7 .. v16}, Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;-><init>(Ljava/lang/String;Ljava/lang/String;ILjava/lang/String;Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;Ljava/lang/String;Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;ZLjava/lang/String;)V

    invoke-direct {v1, v7}, Lcom/chipop/kiemvongoffline/LaunchFlow;->show(Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;)V

    .line 455
    :try_start_0
    iget-object v3, v0, Lcom/chipop/kiemvongoffline/ChainException;->kind:Lcom/chipop/kiemvongoffline/ChainException$Kind;

    sget-object v4, Lcom/chipop/kiemvongoffline/ChainException$Kind;->NETWORK:Lcom/chipop/kiemvongoffline/ChainException$Kind;

    if-eq v3, v4, :cond_1

    iget-object v0, v0, Lcom/chipop/kiemvongoffline/ChainException;->kind:Lcom/chipop/kiemvongoffline/ChainException$Kind;

    sget-object v3, Lcom/chipop/kiemvongoffline/ChainException$Kind;->SERVER:Lcom/chipop/kiemvongoffline/ChainException$Kind;

    if-ne v0, v3, :cond_0

    goto :goto_1

    :cond_0
    move v0, v5

    goto :goto_2

    :cond_1
    :goto_1
    move v0, v6

    .line 456
    :goto_2
    if-eqz v0, :cond_2

    iget-wide v3, v1, Lcom/chipop/kiemvongoffline/LaunchFlow;->retryMs:J

    goto :goto_3

    :cond_2
    const-wide/16 v3, 0x0

    :goto_3
    new-array v0, v5, [Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    invoke-interface {v2, v0}, Ljava/util/List;->toArray([Ljava/lang/Object;)[Ljava/lang/Object;

    move-result-object v0

    check-cast v0, [Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    invoke-direct {v1, v3, v4, v0}, Lcom/chipop/kiemvongoffline/LaunchFlow;->await(J[Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;)Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    move-result-object v0

    .line 457
    sget-object v2, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->REPAIR:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    if-ne v0, v2, :cond_3

    iput-boolean v6, v1, Lcom/chipop/kiemvongoffline/LaunchFlow;->deep:Z

    .line 458
    :cond_3
    iget-boolean v0, v1, Lcom/chipop/kiemvongoffline/LaunchFlow;->serverTried:Z

    if-eqz v0, :cond_5

    .line 459
    iget-boolean v0, v1, Lcom/chipop/kiemvongoffline/LaunchFlow;->deep:Z

    if-eqz v0, :cond_4

    iget-object v0, v1, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    const-string v2, "repair"

    invoke-interface {v0, v2}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->leaveFlag(Ljava/lang/String;)V

    .line 460
    :cond_4
    iget-object v0, v1, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v0}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->restartApp()V
    :try_end_0
    .catch Ljava/lang/InterruptedException; {:try_start_0 .. :try_end_0} :catch_0

    .line 461
    return v5

    .line 463
    :cond_5
    return v6

    .line 464
    :catch_0
    move-exception v0

    .line 465
    return v5

    :pswitch_data_0
    .packed-switch 0x1
        :pswitch_2
        :pswitch_1
        :pswitch_0
    .end packed-switch
.end method

.method private play()V
    .locals 17
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 356
    move-object/from16 v0, p0

    iget-boolean v1, v0, Lcom/chipop/kiemvongoffline/LaunchFlow;->rolledBack:Z

    const/4 v2, 0x2

    const/4 v3, 0x0

    const/4 v4, 0x1

    if-eqz v1, :cond_1

    .line 357
    iput-boolean v3, v0, Lcom/chipop/kiemvongoffline/LaunchFlow;->rolledBack:Z

    .line 358
    new-instance v5, Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;

    sget-object v10, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->GO:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    sget-object v12, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->RETRY_NEW:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    const/4 v13, 0x1

    iget-object v14, v0, Lcom/chipop/kiemvongoffline/LaunchFlow;->note:Ljava/lang/String;

    const-string v6, "\u0110\u00e3 quay v\u1ec1 b\u1ea3n tr\u01b0\u1edbc"

    const-string v7, "B\u1ea3n m\u1edbi kh\u00f4ng m\u1edf \u0111\u01b0\u1ee3c tr\u00ean m\u00e1y n\u00e0y. Nh\u00e2n v\u1eadt v\u1eabn nguy\u00ean, c\u00f3 b\u1ea3n s\u1eeda l\u00e0 app t\u1ef1 m\u1eddi c\u1eadp nh\u1eadt."

    const/4 v8, -0x1

    const-string v9, "V\u00c0O GAME"

    const-string v11, "TH\u1eec L\u1ea0I B\u1ea2N M\u1edaI"

    invoke-direct/range {v5 .. v14}, Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;-><init>(Ljava/lang/String;Ljava/lang/String;ILjava/lang/String;Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;Ljava/lang/String;Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;ZLjava/lang/String;)V

    invoke-direct {v0, v5}, Lcom/chipop/kiemvongoffline/LaunchFlow;->show(Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;)V

    .line 359
    const/4 v1, 0x3

    new-array v1, v1, [Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    sget-object v5, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->GO:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    aput-object v5, v1, v3

    sget-object v5, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->RETRY_NEW:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    aput-object v5, v1, v4

    sget-object v5, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->REPAIR:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    aput-object v5, v1, v2

    invoke-direct {v0, v1}, Lcom/chipop/kiemvongoffline/LaunchFlow;->await([Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;)Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    move-result-object v1

    .line 360
    sget-object v5, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->RETRY_NEW:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    if-ne v1, v5, :cond_0

    .line 361
    iget-object v1, v0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    invoke-virtual {v1}, Lcom/chipop/kiemvongoffline/ChainStore;->clearBad()V

    .line 362
    iput-boolean v4, v0, Lcom/chipop/kiemvongoffline/LaunchFlow;->retryNew:Z

    .line 363
    const-string v1, ""

    iput-object v1, v0, Lcom/chipop/kiemvongoffline/LaunchFlow;->note:Ljava/lang/String;

    .line 364
    invoke-direct {v0}, Lcom/chipop/kiemvongoffline/LaunchFlow;->prepare()V

    goto :goto_0

    .line 365
    :cond_0
    sget-object v5, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->REPAIR:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    if-ne v1, v5, :cond_1

    .line 366
    iput-boolean v4, v0, Lcom/chipop/kiemvongoffline/LaunchFlow;->deep:Z

    .line 367
    invoke-direct {v0}, Lcom/chipop/kiemvongoffline/LaunchFlow;->prepare()V

    .line 370
    :cond_1
    :goto_0
    new-instance v6, Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;

    const/4 v14, 0x1

    iget-object v15, v0, Lcom/chipop/kiemvongoffline/LaunchFlow;->note:Ljava/lang/String;

    const-string v7, "\u0110ang m\u1edf m\u00e1y ch\u1ee7 trong m\u00e1y"

    const-string v8, ""

    const/4 v9, -0x1

    const-string v10, "XIN CH\u1edc\u2026"

    const/4 v11, 0x0

    const/4 v12, 0x0

    const/4 v13, 0x0

    invoke-direct/range {v6 .. v15}, Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;-><init>(Ljava/lang/String;Ljava/lang/String;ILjava/lang/String;Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;Ljava/lang/String;Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;ZLjava/lang/String;)V

    invoke-direct {v0, v6}, Lcom/chipop/kiemvongoffline/LaunchFlow;->show(Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;)V

    .line 371
    iget-object v1, v0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    invoke-virtual {v1}, Lcom/chipop/kiemvongoffline/ChainStore;->launches()I

    move-result v1

    if-nez v1, :cond_2

    iget-object v1, v0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    iget-object v5, v0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    invoke-virtual {v5}, Lcom/chipop/kiemvongoffline/ChainStore;->codeBuild()I

    move-result v5

    invoke-virtual {v1, v5}, Lcom/chipop/kiemvongoffline/ChainStore;->copySavesBefore(I)V

    .line 372
    :cond_2
    iget-object v1, v0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v1}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->prepareBundles()V

    .line 373
    iget-object v1, v0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v1}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->clearMark()V

    .line 374
    iget-object v1, v0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    invoke-virtual {v1}, Lcom/chipop/kiemvongoffline/ChainStore;->noteLaunch()V

    .line 375
    iput-boolean v4, v0, Lcom/chipop/kiemvongoffline/LaunchFlow;->serverTried:Z

    .line 376
    iget-object v1, v0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v1}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->startServer()Ljava/lang/String;

    move-result-object v1

    .line 377
    const-string v5, "repair"

    const-string v6, "heal"

    if-eqz v1, :cond_5

    .line 378
    iget-object v2, v0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v7, "m\u00e1y ch\u1ee7 trong m\u00e1y h\u1ecfng: "

    invoke-virtual {v3, v7}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-interface {v2, v3}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->log(Ljava/lang/String;)V

    .line 379
    iget-object v2, v0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    invoke-virtual {v2}, Lcom/chipop/kiemvongoffline/ChainStore;->unproven()Z

    move-result v2

    if-eqz v2, :cond_3

    .line 380
    iget-object v1, v0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    invoke-virtual {v1, v4}, Lcom/chipop/kiemvongoffline/ChainStore;->rollback(Z)V

    goto :goto_1

    .line 381
    :cond_3
    iget-object v2, v0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v2, v6}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->takeFlag(Ljava/lang/String;)Z

    move-result v2

    if-nez v2, :cond_4

    .line 382
    iget-object v1, v0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v1, v6}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->leaveFlag(Ljava/lang/String;)V

    .line 383
    iget-object v1, v0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v1, v5}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->leaveFlag(Ljava/lang/String;)V

    .line 387
    :goto_1
    iget-object v1, v0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v1}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->restartApp()V

    .line 388
    return-void

    .line 385
    :cond_4
    new-instance v2, Lcom/chipop/kiemvongoffline/ChainException;

    sget-object v3, Lcom/chipop/kiemvongoffline/ChainException$Kind;->CORRUPT:Lcom/chipop/kiemvongoffline/ChainException$Kind;

    new-instance v4, Ljava/lang/StringBuilder;

    invoke-direct {v4}, Ljava/lang/StringBuilder;-><init>()V

    const-string v5, "M\u00e1y ch\u1ee7 trong m\u00e1y ch\u01b0a m\u1edf \u0111\u01b0\u1ee3c: "

    invoke-virtual {v4, v5}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v2, v3, v1}, Lcom/chipop/kiemvongoffline/ChainException;-><init>(Lcom/chipop/kiemvongoffline/ChainException$Kind;Ljava/lang/String;)V

    throw v2

    .line 390
    :cond_5
    iget-object v1, v0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v1, v6}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->takeFlag(Ljava/lang/String;)Z

    .line 391
    iget-boolean v1, v0, Lcom/chipop/kiemvongoffline/LaunchFlow;->repairAsked:Z

    if-nez v1, :cond_6

    new-instance v6, Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;

    const/4 v14, 0x0

    iget-object v15, v0, Lcom/chipop/kiemvongoffline/LaunchFlow;->note:Ljava/lang/String;

    const-string v7, "\u0110ang v\u00e0o Giang H\u1ed3"

    const-string v8, ""

    const/16 v9, 0x64

    const-string v10, "\u0110ANG M\u1ede GAME"

    const/4 v11, 0x0

    const/4 v12, 0x0

    const/4 v13, 0x0

    invoke-direct/range {v6 .. v15}, Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;-><init>(Ljava/lang/String;Ljava/lang/String;ILjava/lang/String;Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;Ljava/lang/String;Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;ZLjava/lang/String;)V

    invoke-direct {v0, v6}, Lcom/chipop/kiemvongoffline/LaunchFlow;->show(Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;)V

    .line 392
    :cond_6
    :goto_2
    iget-object v1, v0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v1}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->resumed()Z

    move-result v1

    if-nez v1, :cond_7

    new-array v1, v4, [Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    sget-object v6, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->RESUMED:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    aput-object v6, v1, v3

    invoke-direct {v0, v1}, Lcom/chipop/kiemvongoffline/LaunchFlow;->await([Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;)Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    goto :goto_2

    .line 393
    :cond_7
    iget-boolean v1, v0, Lcom/chipop/kiemvongoffline/LaunchFlow;->repairAsked:Z

    if-eqz v1, :cond_8

    .line 394
    iget-object v1, v0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v1, v5}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->leaveFlag(Ljava/lang/String;)V

    .line 395
    iget-object v1, v0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v1}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->restartApp()V

    .line 396
    return-void

    .line 398
    :cond_8
    iput-boolean v4, v0, Lcom/chipop/kiemvongoffline/LaunchFlow;->launched:Z

    .line 399
    iget-object v1, v0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v1}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->openGame()V

    .line 401
    :goto_3
    iget-wide v6, v0, Lcom/chipop/kiemvongoffline/LaunchFlow;->openWaitMs:J

    new-array v1, v4, [Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    sget-object v8, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->RESUMED:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    aput-object v8, v1, v3

    invoke-direct {v0, v6, v7, v1}, Lcom/chipop/kiemvongoffline/LaunchFlow;->await(J[Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;)Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    move-result-object v1

    if-nez v1, :cond_9

    iget-object v1, v0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v1}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->resumed()Z

    move-result v1

    if-nez v1, :cond_9

    new-array v1, v4, [Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    sget-object v6, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->RESUMED:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    aput-object v6, v1, v3

    invoke-direct {v0, v1}, Lcom/chipop/kiemvongoffline/LaunchFlow;->await([Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;)Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    .line 402
    :cond_9
    new-instance v7, Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;

    sget-object v12, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->GO:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    const/4 v15, 0x1

    iget-object v1, v0, Lcom/chipop/kiemvongoffline/LaunchFlow;->note:Ljava/lang/String;

    const-string v8, "S\u1eb5n s\u00e0ng"

    const-string v9, ""

    const/16 v10, 0x64

    const-string v11, "V\u00c0O GAME"

    const/4 v13, 0x0

    const/4 v14, 0x0

    move-object/from16 v16, v1

    invoke-direct/range {v7 .. v16}, Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;-><init>(Ljava/lang/String;Ljava/lang/String;ILjava/lang/String;Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;Ljava/lang/String;Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;ZLjava/lang/String;)V

    invoke-direct {v0, v7}, Lcom/chipop/kiemvongoffline/LaunchFlow;->show(Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;)V

    .line 403
    new-array v1, v2, [Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    sget-object v6, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->GO:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    aput-object v6, v1, v3

    sget-object v6, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->REPAIR:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    aput-object v6, v1, v4

    invoke-direct {v0, v1}, Lcom/chipop/kiemvongoffline/LaunchFlow;->await([Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;)Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    move-result-object v1

    .line 404
    sget-object v6, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->REPAIR:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    if-ne v1, v6, :cond_a

    .line 405
    iget-object v1, v0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v1, v5}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->leaveFlag(Ljava/lang/String;)V

    .line 406
    iget-object v1, v0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v1}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->restartApp()V

    .line 407
    return-void

    .line 409
    :cond_a
    iget-object v1, v0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v1}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->openGame()V

    .line 410
    goto :goto_3
.end method

.method private prepare()V
    .locals 14
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 172
    const-string v0, "\u0110ang chu\u1ea9n b\u1ecb d\u1eef li\u1ec7u"

    const-string v1, ""

    const/4 v2, -0x1

    invoke-direct {p0, v0, v1, v2}, Lcom/chipop/kiemvongoffline/LaunchFlow;->work(Ljava/lang/String;Ljava/lang/String;I)V

    .line 173
    iget-object v0, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    invoke-virtual {v0}, Lcom/chipop/kiemvongoffline/ChainStore;->open()V

    .line 174
    iget-object v0, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v0}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->reachedMark()Z

    move-result v0

    if-eqz v0, :cond_0

    .line 175
    iget-object v0, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    invoke-virtual {v0}, Lcom/chipop/kiemvongoffline/ChainStore;->noteReached()V

    .line 176
    iget-object v0, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v0}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->clearMark()V

    .line 178
    :cond_0
    iget-object v0, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    const-string v3, "repair"

    invoke-interface {v0, v3}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->takeFlag(Ljava/lang/String;)Z

    move-result v0

    const/4 v3, 0x1

    if-eqz v0, :cond_1

    iput-boolean v3, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->deep:Z

    .line 179
    :cond_1
    iget-object v0, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    invoke-virtual {v0}, Lcom/chipop/kiemvongoffline/ChainStore;->launches()I

    move-result v0

    const/4 v4, 0x0

    if-lez v0, :cond_2

    move v0, v3

    goto :goto_0

    :cond_2
    move v0, v4

    .line 180
    :goto_0
    iget-object v5, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    invoke-virtual {v5}, Lcom/chipop/kiemvongoffline/ChainStore;->shouldRollback()Z

    move-result v5

    if-eqz v5, :cond_3

    iget-object v5, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    iget-object v6, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v6}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->appStamp()Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v5, v6}, Lcom/chipop/kiemvongoffline/ChainStore;->appChanged(Ljava/lang/String;)Z

    move-result v5

    if-nez v5, :cond_3

    iget-object v5, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    invoke-virtual {v5, v3}, Lcom/chipop/kiemvongoffline/ChainStore;->rollback(Z)V

    .line 181
    :cond_3
    iget-object v5, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    invoke-virtual {v5}, Lcom/chipop/kiemvongoffline/ChainStore;->takeRollbackNotice()Z

    move-result v5

    if-eqz v5, :cond_4

    .line 182
    iput-boolean v3, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->rolledBack:Z

    .line 183
    iput-object v1, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->note:Ljava/lang/String;

    .line 185
    :cond_4
    iget-boolean v5, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->deep:Z

    if-nez v5, :cond_5

    iget-object v5, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    iget-object v6, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v6}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->appStamp()Ljava/lang/String;

    move-result-object v6

    invoke-virtual {v5, v6}, Lcom/chipop/kiemvongoffline/ChainStore;->appChanged(Ljava/lang/String;)Z

    move-result v5

    if-eqz v5, :cond_6

    .line 186
    :cond_5
    iget-object v6, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    iget-object v5, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v5}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->appStamp()Ljava/lang/String;

    move-result-object v7

    iget-object v5, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v5}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->appBuild()I

    move-result v8

    iget-object v5, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v5}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->appVersion()Ljava/lang/String;

    move-result-object v9

    iget-object v5, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v5}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->appFiles()Lcom/chipop/kiemvongoffline/ChainStore$AppFiles;

    move-result-object v10

    new-instance v11, Lcom/chipop/kiemvongoffline/LaunchFlow$$ExternalSyntheticLambda0;

    invoke-direct {v11, p0}, Lcom/chipop/kiemvongoffline/LaunchFlow$$ExternalSyntheticLambda0;-><init>(Lcom/chipop/kiemvongoffline/LaunchFlow;)V

    invoke-virtual/range {v6 .. v11}, Lcom/chipop/kiemvongoffline/ChainStore;->installApp(Ljava/lang/String;ILjava/lang/String;Lcom/chipop/kiemvongoffline/ChainStore$AppFiles;Lcom/chipop/kiemvongoffline/ChainStore$Progress;)V

    .line 188
    :cond_6
    iget-object v5, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v5}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->bundledChain()Ljava/lang/String;

    move-result-object v5

    .line 189
    if-nez v5, :cond_8

    .line 190
    iget-object v0, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v0}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->updates()Z

    move-result v0

    if-eqz v0, :cond_7

    invoke-direct {p0}, Lcom/chipop/kiemvongoffline/LaunchFlow;->updateCodeOnly()V

    .line 191
    :cond_7
    return-void

    .line 193
    :cond_8
    sget-object v6, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-virtual {v5, v6}, Ljava/lang/String;->getBytes(Ljava/nio/charset/Charset;)[B

    move-result-object v6

    .line 194
    invoke-static {v6}, Lcom/chipop/kiemvongoffline/ChainManifest;->sha256([B)Ljava/lang/String;

    move-result-object v7

    .line 195
    invoke-static {v5}, Lcom/chipop/kiemvongoffline/ChainManifest;->parse(Ljava/lang/String;)Lcom/chipop/kiemvongoffline/ChainManifest;

    move-result-object v5

    iget-object v8, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    invoke-virtual {v8}, Lcom/chipop/kiemvongoffline/ChainStore;->installedChain()Lcom/chipop/kiemvongoffline/ChainManifest;

    move-result-object v8

    .line 196
    const/4 v9, 0x0

    if-eqz v8, :cond_a

    iget-object v10, v5, Lcom/chipop/kiemvongoffline/ChainManifest;->head:Ljava/lang/String;

    invoke-virtual {v8, v10}, Lcom/chipop/kiemvongoffline/ChainManifest;->indexOf(Ljava/lang/String;)I

    move-result v10

    if-gez v10, :cond_9

    iget-object v10, v8, Lcom/chipop/kiemvongoffline/ChainManifest;->head:Ljava/lang/String;

    invoke-virtual {v5, v10}, Lcom/chipop/kiemvongoffline/ChainManifest;->indexOf(Ljava/lang/String;)I

    move-result v10

    if-gez v10, :cond_a

    iget v10, v8, Lcom/chipop/kiemvongoffline/ChainManifest;->build:I

    iget v11, v5, Lcom/chipop/kiemvongoffline/ChainManifest;->build:I

    if-le v10, v11, :cond_a

    .line 197
    :cond_9
    nop

    .line 198
    nop

    .line 199
    iget-object v5, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    invoke-virtual {v5}, Lcom/chipop/kiemvongoffline/ChainStore;->installedChainSha()Ljava/lang/String;

    move-result-object v7

    move-object v5, v8

    move-object v6, v9

    .line 201
    :cond_a
    if-eqz v0, :cond_b

    iget-boolean v8, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->deep:Z

    if-nez v8, :cond_b

    const-string v8, "L\u1ea7n tr\u01b0\u1edbc game ch\u01b0a m\u1edf xong, \u0111ang ki\u1ec3m l\u1ea1i d\u1eef li\u1ec7u"

    invoke-direct {p0, v8, v1, v2}, Lcom/chipop/kiemvongoffline/LaunchFlow;->work(Ljava/lang/String;Ljava/lang/String;I)V

    .line 202
    :cond_b
    iget-object v1, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    iget-object v2, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    invoke-virtual {v2}, Lcom/chipop/kiemvongoffline/ChainStore;->currentCode()Lcom/chipop/kiemvongoffline/ChainStore$Code;

    move-result-object v2

    iget-boolean v8, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->deep:Z

    if-nez v8, :cond_d

    if-eqz v0, :cond_c

    goto :goto_1

    :cond_c
    move v8, v4

    goto :goto_2

    :cond_d
    :goto_1
    move v8, v3

    :goto_2
    new-instance v10, Lcom/chipop/kiemvongoffline/LaunchFlow$$ExternalSyntheticLambda0;

    invoke-direct {v10, p0}, Lcom/chipop/kiemvongoffline/LaunchFlow$$ExternalSyntheticLambda0;-><init>(Lcom/chipop/kiemvongoffline/LaunchFlow;)V

    invoke-virtual {v1, v5, v2, v8, v10}, Lcom/chipop/kiemvongoffline/ChainStore;->missing(Lcom/chipop/kiemvongoffline/ChainManifest;Lcom/chipop/kiemvongoffline/ChainStore$Code;ZLcom/chipop/kiemvongoffline/ChainStore$Progress;)Ljava/util/List;

    move-result-object v1

    .line 203
    invoke-interface {v1}, Ljava/util/List;->isEmpty()Z

    move-result v2

    if-eqz v2, :cond_11

    iget-object v2, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    iget-boolean v8, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->deep:Z

    if-nez v8, :cond_f

    if-eqz v0, :cond_e

    goto :goto_3

    :cond_e
    move v0, v4

    goto :goto_4

    :cond_f
    :goto_3
    move v0, v3

    :goto_4
    invoke-virtual {v2, v0}, Lcom/chipop/kiemvongoffline/ChainStore;->codeFilesOk(Z)Z

    move-result v0

    if-nez v0, :cond_10

    invoke-direct {p0}, Lcom/chipop/kiemvongoffline/LaunchFlow;->reapplyCode()Z

    move-result v0

    if-eqz v0, :cond_11

    :cond_10
    move v2, v3

    goto :goto_5

    :cond_11
    move v2, v4

    .line 204
    :goto_5
    if-eqz v2, :cond_12

    iget-object v0, v5, Lcom/chipop/kiemvongoffline/ChainManifest;->head:Ljava/lang/String;

    iget-object v8, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    invoke-virtual {v8}, Lcom/chipop/kiemvongoffline/ChainStore;->head()Ljava/lang/String;

    move-result-object v8

    invoke-virtual {v0, v8}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_12

    .line 205
    invoke-direct {p0, v5, v6, v9}, Lcom/chipop/kiemvongoffline/LaunchFlow;->commit(Lcom/chipop/kiemvongoffline/ChainManifest;[BLcom/chipop/kiemvongoffline/ChainStore$Code;)V

    .line 206
    move-object v6, v9

    .line 208
    :cond_12
    iput-boolean v4, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->deep:Z

    .line 210
    iget-object v0, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v0}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->updates()Z

    move-result v0

    if-eqz v0, :cond_13

    iget-object v0, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v0}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->online()Z

    move-result v0

    if-eqz v0, :cond_13

    invoke-direct {p0}, Lcom/chipop/kiemvongoffline/LaunchFlow;->latest()Lcom/chipop/kiemvongoffline/LaunchFlow$Release;

    move-result-object v0

    goto :goto_6

    :cond_13
    move-object v0, v9

    .line 211
    :goto_6
    nop

    .line 212
    nop

    .line 213
    if-eqz v0, :cond_15

    iget v8, v0, Lcom/chipop/kiemvongoffline/LaunchFlow$Release;->minApk:I

    iget-object v10, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v10}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->appBuild()I

    move-result v10

    if-le v8, v10, :cond_15

    .line 214
    iget-boolean v0, v0, Lcom/chipop/kiemvongoffline/LaunchFlow$Release;->required:Z

    if-eqz v0, :cond_14

    invoke-direct {p0}, Lcom/chipop/kiemvongoffline/LaunchFlow;->askNewApp()V

    .line 215
    :cond_14
    const-string v0, "\u0110\u00e3 c\u00f3 app m\u1edbi tr\u00ean CH Play, c\u1eadp nh\u1eadt app \u0111\u1ec3 nh\u1eadn b\u1ea3n m\u1edbi."

    iput-object v0, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->note:Ljava/lang/String;

    .line 216
    move-object v8, v9

    goto :goto_7

    .line 218
    :cond_15
    move-object v8, v0

    :goto_7
    if-eqz v8, :cond_16

    iget-object v0, v8, Lcom/chipop/kiemvongoffline/LaunchFlow$Release;->chainSha:Ljava/lang/String;

    invoke-virtual {v0}, Ljava/lang/String;->isEmpty()Z

    move-result v0

    if-nez v0, :cond_16

    iget-object v0, v8, Lcom/chipop/kiemvongoffline/LaunchFlow$Release;->chainSha:Ljava/lang/String;

    invoke-virtual {v0, v7}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v0

    if-nez v0, :cond_16

    .line 220
    :try_start_0
    iget-object v0, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v0, v8}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->chainJson(Lcom/chipop/kiemvongoffline/LaunchFlow$Release;)[B

    move-result-object v7
    :try_end_0
    .catch Ljava/lang/Exception; {:try_start_0 .. :try_end_0} :catch_1

    .line 221
    :try_start_1
    new-instance v0, Ljava/lang/String;

    sget-object v10, Ljava/nio/charset/StandardCharsets;->UTF_8:Ljava/nio/charset/Charset;

    invoke-direct {v0, v7, v10}, Ljava/lang/String;-><init>([BLjava/nio/charset/Charset;)V

    invoke-static {v0}, Lcom/chipop/kiemvongoffline/ChainManifest;->parse(Ljava/lang/String;)Lcom/chipop/kiemvongoffline/ChainManifest;

    move-result-object v0
    :try_end_1
    .catch Ljava/lang/Exception; {:try_start_1 .. :try_end_1} :catch_0

    .line 225
    goto :goto_9

    .line 222
    :catch_0
    move-exception v0

    goto :goto_8

    :catch_1
    move-exception v0

    move-object v7, v9

    .line 223
    :goto_8
    iget-object v10, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-virtual {v0}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object v0

    new-instance v11, Ljava/lang/StringBuilder;

    invoke-direct {v11}, Ljava/lang/StringBuilder;-><init>()V

    const-string v12, "danh s\u00e1ch m\u1edbi kh\u00f4ng d\u00f9ng \u0111\u01b0\u1ee3c: "

    invoke-virtual {v11, v12}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v11

    invoke-virtual {v11, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-interface {v10, v0}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->log(Ljava/lang/String;)V

    .line 224
    move-object v0, v9

    goto :goto_9

    .line 227
    :cond_16
    move-object v0, v9

    move-object v7, v0

    :goto_9
    if-eqz v0, :cond_18

    iget v10, v0, Lcom/chipop/kiemvongoffline/ChainManifest;->minApk:I

    iget-object v11, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v11}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->appBuild()I

    move-result v11

    if-gt v10, v11, :cond_17

    iget-object v10, v0, Lcom/chipop/kiemvongoffline/ChainManifest;->head:Ljava/lang/String;

    iget-object v11, v5, Lcom/chipop/kiemvongoffline/ChainManifest;->head:Ljava/lang/String;

    invoke-virtual {v10, v11}, Ljava/lang/String;->equals(Ljava/lang/Object;)Z

    move-result v10

    if-nez v10, :cond_17

    iget-object v10, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    iget-object v11, v0, Lcom/chipop/kiemvongoffline/ChainManifest;->head:Ljava/lang/String;

    invoke-virtual {v10, v11}, Lcom/chipop/kiemvongoffline/ChainStore;->isBadHead(Ljava/lang/String;)Z

    move-result v10

    if-eqz v10, :cond_18

    :cond_17
    move-object v10, v9

    goto :goto_a

    .line 228
    :cond_18
    move-object v10, v0

    :goto_a
    if-eqz v10, :cond_19

    move-object v0, v10

    goto :goto_b

    :cond_19
    move-object v0, v5

    .line 229
    :goto_b
    if-eqz v8, :cond_1b

    iget v11, v8, Lcom/chipop/kiemvongoffline/LaunchFlow$Release;->build:I

    iget-object v12, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    invoke-virtual {v12}, Lcom/chipop/kiemvongoffline/ChainStore;->codeBuild()I

    move-result v12

    if-le v11, v12, :cond_1b

    iget-object v11, v8, Lcom/chipop/kiemvongoffline/LaunchFlow$Release;->codeUrl:Ljava/lang/String;

    invoke-virtual {v11}, Ljava/lang/String;->isEmpty()Z

    move-result v11

    if-nez v11, :cond_1b

    iget-object v11, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    iget v12, v8, Lcom/chipop/kiemvongoffline/LaunchFlow$Release;->build:I

    invoke-virtual {v11, v12}, Lcom/chipop/kiemvongoffline/ChainStore;->isBadCode(I)Z

    move-result v11

    if-nez v11, :cond_1b

    iget-object v11, v8, Lcom/chipop/kiemvongoffline/LaunchFlow$Release;->requiresKey:Ljava/lang/String;

    .line 230
    invoke-virtual {v11}, Ljava/lang/String;->isEmpty()Z

    move-result v11

    if-nez v11, :cond_1a

    iget-object v11, v8, Lcom/chipop/kiemvongoffline/LaunchFlow$Release;->requiresKey:Ljava/lang/String;

    invoke-virtual {v0, v11}, Lcom/chipop/kiemvongoffline/ChainManifest;->indexOf(Ljava/lang/String;)I

    move-result v11

    if-ltz v11, :cond_1b

    :cond_1a
    move v11, v3

    goto :goto_c

    :cond_1b
    move v11, v4

    .line 232
    :goto_c
    const-wide/16 v12, 0x0

    if-nez v2, :cond_22

    .line 234
    iget-object v2, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v2}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->online()Z

    move-result v2

    if-nez v2, :cond_1d

    invoke-direct {p0, v1}, Lcom/chipop/kiemvongoffline/LaunchFlow;->remaining(Ljava/util/List;)J

    move-result-wide v1

    cmp-long v1, v1, v12

    if-gtz v1, :cond_1c

    goto :goto_d

    :cond_1c
    new-instance v0, Lcom/chipop/kiemvongoffline/ChainException;

    sget-object v1, Lcom/chipop/kiemvongoffline/ChainException$Kind;->NETWORK:Lcom/chipop/kiemvongoffline/ChainException$Kind;

    const-string v2, "Ch\u01b0a c\u00f3 m\u1ea1ng"

    invoke-direct {v0, v1, v2}, Lcom/chipop/kiemvongoffline/ChainException;-><init>(Lcom/chipop/kiemvongoffline/ChainException$Kind;Ljava/lang/String;)V

    throw v0

    .line 236
    :cond_1d
    :goto_d
    if-eqz v10, :cond_1e

    goto :goto_e

    :cond_1e
    move-object v7, v6

    :goto_e
    if-eqz v11, :cond_1f

    goto :goto_f

    :cond_1f
    move-object v8, v9

    :goto_f
    :try_start_2
    invoke-direct {p0, v0, v7, v8}, Lcom/chipop/kiemvongoffline/LaunchFlow;->apply(Lcom/chipop/kiemvongoffline/ChainManifest;[BLcom/chipop/kiemvongoffline/LaunchFlow$Release;)V
    :try_end_2
    .catch Lcom/chipop/kiemvongoffline/ChainException; {:try_start_2 .. :try_end_2} :catch_2

    .line 241
    goto :goto_10

    .line 237
    :catch_2
    move-exception v0

    .line 238
    if-nez v10, :cond_20

    if-eqz v11, :cond_21

    :cond_20
    iget-object v1, v0, Lcom/chipop/kiemvongoffline/ChainException;->kind:Lcom/chipop/kiemvongoffline/ChainException$Kind;

    sget-object v2, Lcom/chipop/kiemvongoffline/ChainException$Kind;->NETWORK:Lcom/chipop/kiemvongoffline/ChainException$Kind;

    if-eq v1, v2, :cond_21

    iget-object v1, v0, Lcom/chipop/kiemvongoffline/ChainException;->kind:Lcom/chipop/kiemvongoffline/ChainException$Kind;

    sget-object v2, Lcom/chipop/kiemvongoffline/ChainException$Kind;->NO_SPACE:Lcom/chipop/kiemvongoffline/ChainException$Kind;

    if-eq v1, v2, :cond_21

    .line 239
    iget-object v1, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-virtual {v0}, Lcom/chipop/kiemvongoffline/ChainException;->getMessage()Ljava/lang/String;

    move-result-object v0

    new-instance v2, Ljava/lang/StringBuilder;

    invoke-direct {v2}, Ljava/lang/StringBuilder;-><init>()V

    const-string v3, "b\u1ea3n ph\u00e1t h\u00e0nh m\u1edbi h\u1ecfng: "

    invoke-virtual {v2, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    invoke-interface {v1, v0}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->log(Ljava/lang/String;)V

    .line 240
    invoke-direct {p0, v5, v6, v9}, Lcom/chipop/kiemvongoffline/LaunchFlow;->apply(Lcom/chipop/kiemvongoffline/ChainManifest;[BLcom/chipop/kiemvongoffline/LaunchFlow$Release;)V

    .line 242
    :goto_10
    return-void

    .line 238
    :cond_21
    throw v0

    .line 244
    :cond_22
    if-nez v10, :cond_23

    if-nez v11, :cond_23

    return-void

    .line 245
    :cond_23
    if-eqz v11, :cond_24

    iget-wide v0, v8, Lcom/chipop/kiemvongoffline/LaunchFlow$Release;->codeSize:J

    goto :goto_11

    :cond_24
    move-wide v0, v12

    :goto_11
    if-nez v10, :cond_25

    goto :goto_12

    :cond_25
    iget-object v2, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    iget-object v5, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    invoke-virtual {v5}, Lcom/chipop/kiemvongoffline/ChainStore;->currentCode()Lcom/chipop/kiemvongoffline/ChainStore$Code;

    move-result-object v5

    invoke-virtual {v2, v10, v5, v4, v9}, Lcom/chipop/kiemvongoffline/ChainStore;->missing(Lcom/chipop/kiemvongoffline/ChainManifest;Lcom/chipop/kiemvongoffline/ChainStore$Code;ZLcom/chipop/kiemvongoffline/ChainStore$Progress;)Ljava/util/List;

    move-result-object v2

    invoke-direct {p0, v2}, Lcom/chipop/kiemvongoffline/LaunchFlow;->remaining(Ljava/util/List;)J

    move-result-wide v12

    :goto_12
    add-long/2addr v0, v12

    .line 246
    iget-boolean v2, v8, Lcom/chipop/kiemvongoffline/LaunchFlow$Release;->required:Z

    if-nez v2, :cond_26

    iget-wide v5, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->autoBytes:J

    cmp-long v2, v0, v5

    if-ltz v2, :cond_26

    iget-boolean v2, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->retryNew:Z

    if-nez v2, :cond_26

    move v2, v3

    goto :goto_13

    :cond_26
    move v2, v4

    :goto_13
    if-eqz v2, :cond_27

    invoke-direct {p0, v8, v0, v1}, Lcom/chipop/kiemvongoffline/LaunchFlow;->askUpdate(Lcom/chipop/kiemvongoffline/LaunchFlow$Release;J)Z

    move-result v0

    if-eqz v0, :cond_28

    :cond_27
    move v4, v3

    .line 248
    :cond_28
    if-eqz v4, :cond_2b

    .line 249
    if-eqz v2, :cond_29

    :try_start_3
    iget-object v0, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v0}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->metered()Z

    move-result v0

    if-eqz v0, :cond_29

    iput-boolean v3, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->meteredOk:Z

    .line 250
    :cond_29
    if-eqz v11, :cond_2a

    move-object v9, v8

    :cond_2a
    invoke-direct {p0, v10, v7, v9}, Lcom/chipop/kiemvongoffline/LaunchFlow;->apply(Lcom/chipop/kiemvongoffline/ChainManifest;[BLcom/chipop/kiemvongoffline/LaunchFlow$Release;)V

    goto :goto_15

    .line 251
    :cond_2b
    if-eqz v11, :cond_2d

    iget-object v0, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    iget-object v1, v8, Lcom/chipop/kiemvongoffline/LaunchFlow$Release;->requiresKey:Ljava/lang/String;

    invoke-virtual {v0, v1}, Lcom/chipop/kiemvongoffline/ChainStore;->hasLink(Ljava/lang/String;)Z

    move-result v0

    if-eqz v0, :cond_2d

    .line 252
    invoke-direct {p0, v9, v9, v8}, Lcom/chipop/kiemvongoffline/LaunchFlow;->apply(Lcom/chipop/kiemvongoffline/ChainManifest;[BLcom/chipop/kiemvongoffline/LaunchFlow$Release;)V
    :try_end_3
    .catch Lcom/chipop/kiemvongoffline/ChainException; {:try_start_3 .. :try_end_3} :catch_4
    .catch Ljava/io/IOException; {:try_start_3 .. :try_end_3} :catch_3

    goto :goto_15

    .line 254
    :catch_3
    move-exception v0

    goto :goto_14

    :catch_4
    move-exception v0

    .line 255
    :goto_14
    iget-boolean v1, v8, Lcom/chipop/kiemvongoffline/LaunchFlow$Release;->required:Z

    if-nez v1, :cond_2c

    .line 256
    iget-object v1, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    invoke-virtual {v1}, Lcom/chipop/kiemvongoffline/ChainStore;->open()V

    .line 257
    iget-object v1, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-virtual {v0}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object v2

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "c\u1eadp nh\u1eadt ch\u01b0a \u0111\u01b0\u1ee3c: "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v2

    invoke-virtual {v2}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v2

    invoke-interface {v1, v2}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->log(Ljava/lang/String;)V

    .line 258
    invoke-virtual {v0}, Ljava/lang/Exception;->getMessage()Ljava/lang/String;

    move-result-object v0

    new-instance v1, Ljava/lang/StringBuilder;

    invoke-direct {v1}, Ljava/lang/StringBuilder;-><init>()V

    const-string v2, "Ch\u01b0a c\u1eadp nh\u1eadt \u0111\u01b0\u1ee3c ("

    invoke-virtual {v1, v2}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    const-string v1, "). \u0110ang ch\u01a1i b\u1ea3n hi\u1ec7n t\u1ea1i, l\u1ea7n m\u1edf sau s\u1ebd th\u1eed l\u1ea1i."

    invoke-virtual {v0, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v0

    invoke-virtual {v0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v0

    iput-object v0, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->note:Ljava/lang/String;

    goto :goto_16

    .line 255
    :cond_2c
    throw v0

    .line 259
    :cond_2d
    :goto_15
    nop

    .line 260
    :goto_16
    return-void
.end method

.method private reapplyCode()Z
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/io/IOException;,
            Lcom/chipop/kiemvongoffline/ChainException;
        }
    .end annotation

    .line 279
    iget-object v0, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    invoke-virtual {v0}, Lcom/chipop/kiemvongoffline/ChainStore;->currentCode()Lcom/chipop/kiemvongoffline/ChainStore$Code;

    move-result-object v0

    .line 280
    const/4 v1, 0x1

    if-nez v0, :cond_0

    return v1

    .line 281
    :cond_0
    iget-object v2, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    const/4 v3, 0x0

    invoke-virtual {v2, v3, v3, v0}, Lcom/chipop/kiemvongoffline/ChainStore;->commit(Lcom/chipop/kiemvongoffline/ChainManifest;[BLcom/chipop/kiemvongoffline/ChainStore$Code;)V

    .line 282
    return v1
.end method

.method private remaining(Ljava/util/List;)J
    .locals 5
    .annotation system Ldalvik/annotation/Signature;
        value = {
            "(",
            "Ljava/util/List<",
            "Lcom/chipop/kiemvongoffline/ChainManifest$Entry;",
            ">;)J"
        }
    .end annotation

    .line 347
    const/4 v0, 0x0

    invoke-virtual {p0, v0}, Lcom/chipop/kiemvongoffline/LaunchFlow;->downloader(Lcom/chipop/kiemvongoffline/ChainDownloader$Listener;)Lcom/chipop/kiemvongoffline/ChainDownloader;

    move-result-object v0

    .line 348
    nop

    .line 349
    invoke-interface {p1}, Ljava/util/List;->iterator()Ljava/util/Iterator;

    move-result-object p1

    const-wide/16 v1, 0x0

    :goto_0
    invoke-interface {p1}, Ljava/util/Iterator;->hasNext()Z

    move-result v3

    if-eqz v3, :cond_0

    invoke-interface {p1}, Ljava/util/Iterator;->next()Ljava/lang/Object;

    move-result-object v3

    check-cast v3, Lcom/chipop/kiemvongoffline/ChainManifest$Entry;

    invoke-virtual {v0, v3}, Lcom/chipop/kiemvongoffline/ChainDownloader;->remaining(Lcom/chipop/kiemvongoffline/ChainManifest$Entry;)J

    move-result-wide v3

    add-long/2addr v1, v3

    goto :goto_0

    .line 350
    :cond_0
    return-wide v1
.end method

.method private show(Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;)V
    .locals 1

    .line 486
    iput-object p1, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->ui:Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;

    .line 487
    iget-object v0, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v0, p1}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->show(Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;)V

    .line 488
    return-void
.end method

.method static size(J)Ljava/lang/String;
    .locals 5

    .line 540
    const-wide/32 v0, 0x40000000

    cmp-long v0, p0, v0

    const/16 v1, 0x2c

    const/16 v2, 0x2e

    if-ltz v0, :cond_0

    sget-object v0, Ljava/util/Locale;->ROOT:Ljava/util/Locale;

    long-to-double p0, p0

    const-wide/high16 v3, 0x41d0000000000000L    # 1.073741824E9

    div-double/2addr p0, v3

    invoke-static {p0, p1}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object p0

    filled-new-array {p0}, [Ljava/lang/Object;

    move-result-object p0

    const-string p1, "%.2f GB"

    invoke-static {v0, p1, p0}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p0, v2, v1}, Ljava/lang/String;->replace(CC)Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 541
    :cond_0
    const-wide/32 v3, 0xa00000

    cmp-long v0, p0, v3

    if-ltz v0, :cond_1

    const/16 v0, 0x14

    shr-long/2addr p0, v0

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, p0, p1}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string p1, " MB"

    invoke-virtual {p0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 542
    :cond_1
    const-wide/32 v3, 0x100000

    cmp-long v0, p0, v3

    if-ltz v0, :cond_2

    sget-object v0, Ljava/util/Locale;->ROOT:Ljava/util/Locale;

    long-to-double p0, p0

    const-wide/high16 v3, 0x4130000000000000L    # 1048576.0

    div-double/2addr p0, v3

    invoke-static {p0, p1}, Ljava/lang/Double;->valueOf(D)Ljava/lang/Double;

    move-result-object p0

    filled-new-array {p0}, [Ljava/lang/Object;

    move-result-object p0

    const-string p1, "%.1f MB"

    invoke-static {v0, p1, p0}, Ljava/lang/String;->format(Ljava/util/Locale;Ljava/lang/String;[Ljava/lang/Object;)Ljava/lang/String;

    move-result-object p0

    invoke-virtual {p0, v2, v1}, Ljava/lang/String;->replace(CC)Ljava/lang/String;

    move-result-object p0

    return-object p0

    .line 543
    :cond_2
    const/16 v0, 0xa

    shr-long/2addr p0, v0

    new-instance v0, Ljava/lang/StringBuilder;

    invoke-direct {v0}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v0, p0, p1}, Ljava/lang/StringBuilder;->append(J)Ljava/lang/StringBuilder;

    move-result-object p0

    const-string p1, " KB"

    invoke-virtual {p0, p1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object p0

    invoke-virtual {p0}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object p0

    return-object p0
.end method

.method private updateCodeOnly()V
    .locals 4
    .annotation system Ldalvik/annotation/Throws;
        value = {
            Ljava/lang/Exception;
        }
    .end annotation

    .line 264
    iget-object v0, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v0}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->online()Z

    move-result v0

    const/4 v1, 0x0

    if-eqz v0, :cond_0

    invoke-direct {p0}, Lcom/chipop/kiemvongoffline/LaunchFlow;->latest()Lcom/chipop/kiemvongoffline/LaunchFlow$Release;

    move-result-object v0

    goto :goto_0

    :cond_0
    move-object v0, v1

    .line 265
    :goto_0
    if-eqz v0, :cond_1

    iget v2, v0, Lcom/chipop/kiemvongoffline/LaunchFlow$Release;->minApk:I

    iget-object v3, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v3}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->appBuild()I

    move-result v3

    if-gt v2, v3, :cond_1

    iget v2, v0, Lcom/chipop/kiemvongoffline/LaunchFlow$Release;->build:I

    iget-object v3, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    invoke-virtual {v3}, Lcom/chipop/kiemvongoffline/ChainStore;->codeBuild()I

    move-result v3

    if-le v2, v3, :cond_1

    iget-object v2, v0, Lcom/chipop/kiemvongoffline/LaunchFlow$Release;->requiresKey:Ljava/lang/String;

    invoke-virtual {v2}, Ljava/lang/String;->isEmpty()Z

    move-result v2

    if-eqz v2, :cond_1

    iget-object v2, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    iget v3, v0, Lcom/chipop/kiemvongoffline/LaunchFlow$Release;->build:I

    invoke-virtual {v2, v3}, Lcom/chipop/kiemvongoffline/ChainStore;->isBadCode(I)Z

    move-result v2

    if-nez v2, :cond_1

    invoke-direct {p0, v1, v1, v0}, Lcom/chipop/kiemvongoffline/LaunchFlow;->apply(Lcom/chipop/kiemvongoffline/ChainManifest;[BLcom/chipop/kiemvongoffline/LaunchFlow$Release;)V

    .line 266
    :cond_1
    return-void
.end method

.method private work(Ljava/lang/String;Ljava/lang/String;I)V
    .locals 10

    .line 491
    new-instance v0, Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;

    const/4 v8, 0x0

    iget-object v9, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->note:Ljava/lang/String;

    const-string v4, "XIN CH\u1edc\u2026"

    const/4 v5, 0x0

    const/4 v6, 0x0

    const/4 v7, 0x0

    move-object v1, p1

    move-object v2, p2

    move v3, p3

    invoke-direct/range {v0 .. v9}, Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;-><init>(Ljava/lang/String;Ljava/lang/String;ILjava/lang/String;Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;Ljava/lang/String;Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;ZLjava/lang/String;)V

    invoke-direct {p0, v0}, Lcom/chipop/kiemvongoffline/LaunchFlow;->show(Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;)V

    .line 492
    return-void
.end method


# virtual methods
.method current()Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;
    .locals 1

    .line 140
    iget-object v0, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->ui:Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;

    return-object v0
.end method

.method downloader(Lcom/chipop/kiemvongoffline/ChainDownloader$Listener;)Lcom/chipop/kiemvongoffline/ChainDownloader;
    .locals 3

    .line 343
    new-instance v0, Lcom/chipop/kiemvongoffline/ChainDownloader;

    iget-object v1, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    iget-object v1, v1, Lcom/chipop/kiemvongoffline/ChainStore;->stageExt:Ljava/io/File;

    iget-object v2, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    iget-object v2, v2, Lcom/chipop/kiemvongoffline/ChainStore;->stageInt:Ljava/io/File;

    invoke-direct {v0, v1, v2, p1}, Lcom/chipop/kiemvongoffline/ChainDownloader;-><init>(Ljava/io/File;Ljava/io/File;Lcom/chipop/kiemvongoffline/ChainDownloader$Listener;)V

    return-object v0
.end method

.method launched()Z
    .locals 1

    .line 144
    iget-boolean v0, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->launched:Z

    return v0
.end method

.method press(Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;)V
    .locals 13

    .line 129
    iget-object v0, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->ui:Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;

    .line 130
    sget-object v1, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->RESUMED:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    const/4 v2, 0x1

    if-eq p1, v1, :cond_1

    sget-object v1, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->NETWORK:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    if-eq p1, v1, :cond_1

    if-eqz v0, :cond_0

    iget-object v1, v0, Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;->mainCmd:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    if-eq p1, v1, :cond_1

    iget-object v1, v0, Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;->altCmd:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    if-eq p1, v1, :cond_1

    sget-object v1, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->REPAIR:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    if-ne p1, v1, :cond_0

    iget-boolean v1, v0, Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;->repair:Z

    if-eqz v1, :cond_0

    goto :goto_0

    :cond_0
    const/4 v1, 0x0

    goto :goto_1

    :cond_1
    :goto_0
    move v1, v2

    .line 131
    :goto_1
    if-nez v1, :cond_2

    return-void

    .line 132
    :cond_2
    sget-object v1, Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;->REPAIR:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    if-ne p1, v1, :cond_3

    iget-object v0, v0, Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;->mainCmd:Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;

    if-nez v0, :cond_3

    .line 133
    iput-boolean v2, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->repairAsked:Z

    .line 134
    new-instance v3, Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;

    const/4 v11, 0x0

    const-string v12, ""

    const-string v4, "\u0110ang chuy\u1ec3n sang s\u1eeda d\u1eef li\u1ec7u"

    const-string v5, "Ch\u1edd v\u00e0i gi\u00e2y, nh\u00e2n v\u1eadt kh\u00f4ng b\u1ecb \u0111\u1ee5ng t\u1edbi."

    const/4 v6, -0x1

    const-string v7, "XIN CH\u1edc\u2026"

    const/4 v8, 0x0

    const/4 v9, 0x0

    const/4 v10, 0x0

    invoke-direct/range {v3 .. v12}, Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;-><init>(Ljava/lang/String;Ljava/lang/String;ILjava/lang/String;Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;Ljava/lang/String;Lcom/chipop/kiemvongoffline/LaunchFlow$Cmd;ZLjava/lang/String;)V

    invoke-direct {p0, v3}, Lcom/chipop/kiemvongoffline/LaunchFlow;->show(Lcom/chipop/kiemvongoffline/LaunchFlow$Ui;)V

    .line 136
    :cond_3
    iget-object v0, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->cmds:Ljava/util/concurrent/LinkedBlockingQueue;

    invoke-virtual {v0, p1}, Ljava/util/concurrent/LinkedBlockingQueue;->offer(Ljava/lang/Object;)Z

    .line 137
    return-void
.end method

.method public run()V
    .locals 7

    .line 149
    const-string v0, ": "

    iget-object v1, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    invoke-interface {v1}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->lastExit()Ljava/lang/String;

    move-result-object v1

    iput-object v1, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->note:Ljava/lang/String;

    .line 152
    :goto_0
    :try_start_0
    invoke-direct {p0}, Lcom/chipop/kiemvongoffline/LaunchFlow;->prepare()V

    .line 153
    invoke-direct {p0}, Lcom/chipop/kiemvongoffline/LaunchFlow;->play()V
    :try_end_0
    .catch Ljava/lang/InterruptedException; {:try_start_0 .. :try_end_0} :catch_1
    .catch Lcom/chipop/kiemvongoffline/ChainException; {:try_start_0 .. :try_end_0} :catch_0
    .catchall {:try_start_0 .. :try_end_0} :catchall_0

    .line 154
    return-void

    .line 160
    :catchall_0
    move-exception v1

    .line 161
    iget-object v2, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    new-instance v3, Ljava/lang/StringBuilder;

    invoke-direct {v3}, Ljava/lang/StringBuilder;-><init>()V

    const-string v4, "l\u1ed7i "

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-interface {v2, v3}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->log(Ljava/lang/String;)V

    .line 162
    instance-of v2, v1, Ljava/io/IOException;

    if-eqz v2, :cond_0

    iget-object v2, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->store:Lcom/chipop/kiemvongoffline/ChainStore;

    invoke-virtual {v2}, Lcom/chipop/kiemvongoffline/ChainStore;->lowSpace()Z

    move-result v2

    if-eqz v2, :cond_0

    .line 163
    new-instance v1, Lcom/chipop/kiemvongoffline/ChainException;

    sget-object v2, Lcom/chipop/kiemvongoffline/ChainException$Kind;->NO_SPACE:Lcom/chipop/kiemvongoffline/ChainException$Kind;

    const-string v3, "Thi\u1ebfu b\u1ed9 nh\u1edb tr\u1ed1ng"

    const-wide/32 v4, 0x6400000

    invoke-direct {v1, v2, v3, v4, v5}, Lcom/chipop/kiemvongoffline/ChainException;-><init>(Lcom/chipop/kiemvongoffline/ChainException$Kind;Ljava/lang/String;J)V

    invoke-direct {p0, v1}, Lcom/chipop/kiemvongoffline/LaunchFlow;->onError(Lcom/chipop/kiemvongoffline/ChainException;)Z

    move-result v1

    if-nez v1, :cond_2

    return-void

    .line 164
    :cond_0
    new-instance v2, Lcom/chipop/kiemvongoffline/ChainException;

    sget-object v3, Lcom/chipop/kiemvongoffline/ChainException$Kind;->CORRUPT:Lcom/chipop/kiemvongoffline/ChainException$Kind;

    invoke-virtual {v1}, Ljava/lang/Object;->getClass()Ljava/lang/Class;

    move-result-object v4

    invoke-virtual {v4}, Ljava/lang/Class;->getSimpleName()Ljava/lang/String;

    move-result-object v4

    invoke-virtual {v1}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v5

    if-nez v5, :cond_1

    const-string v1, ""

    goto :goto_1

    :cond_1
    invoke-virtual {v1}, Ljava/lang/Throwable;->getMessage()Ljava/lang/String;

    move-result-object v1

    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    invoke-virtual {v5, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    :goto_1
    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    const-string v6, "L\u1ed7i "

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v4

    invoke-virtual {v4, v1}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v1

    invoke-virtual {v1}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v1

    invoke-direct {v2, v3, v1}, Lcom/chipop/kiemvongoffline/ChainException;-><init>(Lcom/chipop/kiemvongoffline/ChainException$Kind;Ljava/lang/String;)V

    invoke-direct {p0, v2}, Lcom/chipop/kiemvongoffline/LaunchFlow;->onError(Lcom/chipop/kiemvongoffline/ChainException;)Z

    move-result v1

    if-nez v1, :cond_2

    return-void

    .line 157
    :catch_0
    move-exception v1

    .line 158
    iget-object v2, p0, Lcom/chipop/kiemvongoffline/LaunchFlow;->env:Lcom/chipop/kiemvongoffline/LaunchFlow$Env;

    iget-object v3, v1, Lcom/chipop/kiemvongoffline/ChainException;->kind:Lcom/chipop/kiemvongoffline/ChainException$Kind;

    invoke-virtual {v1}, Lcom/chipop/kiemvongoffline/ChainException;->getMessage()Ljava/lang/String;

    move-result-object v4

    new-instance v5, Ljava/lang/StringBuilder;

    invoke-direct {v5}, Ljava/lang/StringBuilder;-><init>()V

    const-string v6, "chain "

    invoke-virtual {v5, v6}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v5

    invoke-virtual {v5, v3}, Ljava/lang/StringBuilder;->append(Ljava/lang/Object;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v0}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3, v4}, Ljava/lang/StringBuilder;->append(Ljava/lang/String;)Ljava/lang/StringBuilder;

    move-result-object v3

    invoke-virtual {v3}, Ljava/lang/StringBuilder;->toString()Ljava/lang/String;

    move-result-object v3

    invoke-interface {v2, v3}, Lcom/chipop/kiemvongoffline/LaunchFlow$Env;->log(Ljava/lang/String;)V

    .line 159
    invoke-direct {p0, v1}, Lcom/chipop/kiemvongoffline/LaunchFlow;->onError(Lcom/chipop/kiemvongoffline/ChainException;)Z

    move-result v1

    if-nez v1, :cond_2

    return-void

    .line 165
    :cond_2
    goto/16 :goto_0

    .line 155
    :catch_1
    move-exception v0

    .line 156
    return-void
.end method
