#pragma semicolon 1 
#pragma newdecls optional 
#include <sourcemod>
#include <sdkhooks>
int rl = 0;
int real = 0;
public Plugin myinfo =
{
	name = "MijiGamin1's Fun Plugin",
	author = "MijiGamin1",
	description = "My first plugin ever",
	version = "1.0",
	url = "https://mijigamin1.github.io/mijimporium/index.html"
};
public OnPluginStart() { // glorified .cfg file
    ServerCommand("sv_cheats 1");
    ServerCommand("sv_autobunnyhopping 1");
    ServerCommand("sv_enablebunnyhopping 1");
    ServerCommand("cl_showpos 1");
    ServerCommand("mp_autokick 0");
    ServerCommand("mp_friendlyfire 1");
    ServerCommand("mp_tkpunish 0");
}

public void OnClientPutInServer(int client) 
{   
    SDKHook(client, SDKHook_OnTakeDamage, OnTakeDamage);
    HookEvent("player_death", Event_PlayerDeath); 
    HookEvent("round_start", Event_RoundStart, EventHookMode_PostNoCopy); // hooks to detect player damage, death, and round start
    if (!IsFakeClient(client)) { // var that tracks how many real (non-bot) players are in game
        real = real + 1;
    }
}
public Action:OnTakeDamage(victim, &attacker, &inflictor, &Float:damage, &damagetype) // full damage on tk
{
    if (GetClientTeam(victim) == GetClientTeam(attacker)) { // checks if victim is on same team as attacker, then increases damage if so
	    damage /= 0.35;
	    return Plugin_Changed;
    }
    return Plugin_Continue;
}
public Action Event_PlayerDeath(Event event, const char[] name, bool dontBroadcast) 
{
    if (!IsFakeClient(GetClientOfUserId(event.GetInt("userid")))) { // if real player dies, rl--
        rl = rl - 1;
    }
    if (rl == 0) { // if no real players alive anymore, send "bot_kill" command
        ServerCommand("bot_kill");
    }
}  
public void Event_RoundStart(Handle event, const char[] name, bool dontBroadcast) // sets "amount of real players left" variable to previously defined "real" variable
{
    rl = real;
}