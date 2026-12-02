using System;
using System.Collections.Generic;
using System.Diagnostics.CodeAnalysis;
using CounterStrikeSharp.API;
using CounterStrikeSharp.API.Core;
using CounterStrikeSharp.API.Modules.Timers;
using Microsoft.Extensions.Logging;

namespace NadeSystem;

public partial class NadeSystemPlugin
{
    private bool _careerBudgetStarted;
    private readonly CareerNadeBudget _careerBudget = new();

    private static bool IsAutonomousBot([NotNullWhen(true)] CCSPlayerController? player)
    {
        if (player is not { IsValid: true, IsHLTV: false, ControllingBot: false,
                HasBeenControlledByPlayerThisRound: false }) return false;
        var pawn = player.PlayerPawn.Value;
        // With player identities enabled, the controller can look human while its pawn still has a CS bot.
        if (pawn is not { IsValid: true } || (!player.IsBot && pawn.Bot is null)) return false;
        var owner = player.OriginalControllerOfCurrentPawn.Value;
        return owner is not { IsValid: true } || owner.Handle == player.Handle;
    }

    private void StartCareerBudget()
    {
        _careerBudgetStarted = true;
        _roundNadeMoneyPerBot.Clear();
        foreach (var bot in Utilities.FindAllEntitiesByDesignerName<CCSPlayerController>("cs_player_controller"))
        {
            if (!IsAutonomousBot(bot) || !bot.PawnIsAlive || bot.TeamNum is not (2 or 3)
                || bot.InGameMoneyServices is not { } money) continue;
            int available = Math.Max(0, money.Account);
            _roundNadeMoneyPerBot[bot.Index] = available;
            _careerBudget.AddBot(bot.Index, bot.TeamNum, available >= 300);
        }
        Logger.LogInformation("Grenade budget: preset={Preset} lineups={Lineups} bots={Bots}",
            _botNadesMode, _mapNades.Count, _roundNadeMoneyPerBot.Count);
        int generation = _careerBudget.Generation;
        foreach (float seconds in new[] { 30f, 60f, 90f })
            AddTimer(seconds, () =>
            {
                if (generation != _careerBudget.Generation || _roundOver) return;
                _careerBudget.Decay(index =>
                {
                    var bot = Utilities.GetPlayerFromIndex((int)index);
                    return IsAutonomousBot(bot) && bot.PawnIsAlive;
                }, Random.Shared.NextDouble);
            }, TimerFlags.STOP_ON_MAPCHANGE);
    }

    private static ulong TargetMask(FlashTargetEvaluation? evaluation)
    {
        ulong mask = 0;
        if (evaluation is { } value)
            foreach (var enemy in value.BlindableEnemies)
                if (enemy.Slot >= 0 && enemy.Slot < 64) mask |= 1UL << enemy.Slot;
        return mask;
    }

    private bool TryQueueCareerGrenade(CCSPlayerController bot, GrenadeData grenade,
        ulong targets = 0, Action<bool>? completed = null)
    {
        if (_botNadesMode == "off" || _roundOver || _freezeEndTime <= 0f
            || !IsAutonomousBot(bot) || !bot.PawnIsAlive
            || _replayBots.Contains(bot.Index) || IsOnCooldown(grenade.Id)) return false;
        string type = grenade.GrenadeType == "incgrenade" ? "molotov" : grenade.GrenadeType;
        var money = bot.InGameMoneyServices;
        var costs = bot.TeamNum == 3 ? CostCT : CostT;
        if (money == null || !costs.TryGetValue(type, out int cost) || money.Account < cost
            || !HasLockedNadeMoney(bot.Index, cost)) return false;
        int spent = _roundSpendPerBot.GetValueOrDefault(bot.Index);
        if (spent + cost > GetRoundSpendCap(bot.TeamNum == 3, _poorBots.Contains(bot.Index))) return false;
        var landing = grenade.LandingPosition;
        var ticket = _careerBudget.Reserve(bot.Index, bot.TeamNum, type, Server.CurrentTime,
            landing.X, landing.Y, landing.Z, targets);
        if (ticket == null) return false;
        _replayBots.Add(bot.Index);
        RegisterCooldown(grenade.Id, type);
        SpawnProjectile(bot, grenade, spawned =>
        {
            if (ticket.Generation != _careerBudget.Generation) return;
            if (!_careerBudget.Complete(ticket, spawned, Server.CurrentTime))
            {
                _replayBots.Remove(ticket.Bot);
                _cooldowns.RemoveAll(c => c.GrenadeId == grenade.Id);
                completed?.Invoke(false);
                return;
            }
            // The projectile exists. Never refund it because a later visual or
            // network notification fails; this is the single commit point.
            money.Account = Math.Max(0, money.Account - cost);
            _roundSpendPerBot[ticket.Bot] = spent + cost;
            SpendLockedNadeMoney(ticket.Bot, cost);
            IncrementCount(type, ticket.Team);
            IncrementBotCount(type, ticket.Bot);
            if (type == "smoke" && Server.CurrentTime - _freezeEndTime < 5f)
                _earlySmokeCountByTeam[ticket.Team] = _earlySmokeCountByTeam.GetValueOrDefault(ticket.Team) + 1;
            AddTimer(1f, () =>
            {
                if (ticket.Generation == _careerBudget.Generation) _replayBots.Remove(ticket.Bot);
            }, TimerFlags.STOP_ON_MAPCHANGE);
            completed?.Invoke(true);
            Utilities.SetStateChanged(bot, "CCSPlayerController", "m_pInGameMoneyServices");
        }, () => ticket.Generation == _careerBudget.Generation && !_roundOver
            && IsAutonomousBot(bot) && bot.PawnIsAlive && bot.TeamNum == ticket.Team && money.Account >= cost);
        return true;
    }
}
