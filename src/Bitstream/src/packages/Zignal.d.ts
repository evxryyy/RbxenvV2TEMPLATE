interface Connection<T extends Array<unknown> = Array<unknown>> {
    readonly Connected: boolean;
    Disconnect(): void;
}

declare class Signal<T extends Array<unknown> = []> {
    constructor();

    Fire(...args: T): void;
    Wait(): LuaTuple<T>;
    Once(func: (...args: T) => void): Connection<T>;
    Connect(func: (...args: T) => void): Connection<T>;
    DisconnectAll(): void;
}

export = Signal;