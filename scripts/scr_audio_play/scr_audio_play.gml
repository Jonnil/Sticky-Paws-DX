function scr_audio_play(sound_id, what_volume_source = volume_source.sound, volume_modifier = 1) /* This script is to simplify code when wanting to add sound effects to the game */
{
	var sound_exists = sound_id >= 0;
	
	if (sound_exists) /* Check if the sound even exists, otherwise the game can crash */
	{
		var falloff_ref_dist = 128;
		var fallof_max_dist = 4000;
		var fallof_factor = 1;
		
		#region /* Different audio sources play differently */
		if (what_volume_source == volume_source.ambient)
		{
			audio_sound_gain(sound_id, global.volume_ambient * volume_modifier * global.volume_main, 0);
			
			if (!audio_is_playing(sound_id))
			{
				audio_play_sound(sound_id, 0, true);
			}
		}
		else
		if (what_volume_source == volume_source.footstep)
		{
			audio_sound_gain(sound_id, global.volume_footstep * volume_modifier * global.volume_main, 0);
			audio_stop_sound(sound_id); /* Stop same sound effects from playing before playing another of the same sound effect */
			
			if (!audio_is_playing(sound_id))
			{
				audio_play_sound_at(sound_id, x, y, 0, falloff_ref_dist, fallof_max_dist, fallof_factor, false, 0);
			}
		}
		else
		if (what_volume_source == volume_source.melody)
		{
			audio_sound_gain(sound_id, global.volume_melody * volume_modifier * global.volume_main, 0);
			
			if (!audio_is_playing(sound_id))
			{
				audio_play_sound(sound_id, 0, false);
			}
		}
		else
		if (what_volume_source == volume_source.music)
		{
			audio_sound_gain(sound_id, global.volume_music * volume_modifier * global.volume_main, 0);
			
			if (!audio_is_playing(sound_id))
			{
				audio_play_sound(sound_id, 0, true);
			}
		}
		else
		if (what_volume_source == volume_source.sound)
		{
			audio_sound_gain(sound_id, global.volume_sound * volume_modifier * global.volume_main, 0);
			audio_stop_sound(sound_id); /* Stop same sound effects from playing before playing another of the same sound effect */
			
			if (!audio_is_playing(sound_id))
			{
				audio_play_sound_at(sound_id, x, y, 0, falloff_ref_dist, fallof_max_dist, fallof_factor, false, 0);
			}
		}
		else
		if (what_volume_source == volume_source.voice)
		{
			var player_voice = object_index == obj_player || object_index == obj_player_lose;
			if (player_voice)
			{
				scr_player_voice_update();
				if (scr_player_is_underwater())
				{
					return;
				}
			}

			if (object_index == obj_player)
			{
				scr_player_move_choose_voice_clips(); /* If "obj player" is running this "scr audio play" script, then choose random voice clip with this custom script */
			}
			
			audio_sound_gain(sound_id, global.volume_voice * volume_modifier * global.volume_main, 0);
			audio_stop_sound(sound_id); /* Stop same sound effects from playing before playing another of the same sound effect */
			
			if (variable_instance_exists(self, "default_voice_pitch"))
			{
				audio_sound_pitch(sound_id, default_voice_pitch);
			}
			
			if (!audio_is_playing(sound_id))
			{
				voice = audio_play_sound(sound_id, 0, false);
				if (player_voice && voice >= 0)
				{
					if (!variable_instance_exists(id, "player_voice_instances"))
					{
						player_voice_instances = [];
					}
					array_push(player_voice_instances, voice);
				}
			}
		}
		#endregion /* Different audio sources play differently END */
		
	}
}

function scr_player_voice_update()
{
	if (!variable_instance_exists(id, "player_voice_instances"))
	{
		return;
	}

	var underwater = scr_player_is_underwater();
	var active_voices = [];
	for (var i = 0; i < array_length(player_voice_instances); i++)
	{
		var playing_voice = player_voice_instances[i];
		if (audio_is_playing(playing_voice))
		{
			if (underwater)
			{
				audio_stop_sound(playing_voice); /* Stop only this player's playback instance */
			}
			else
			{
				array_push(active_voices, playing_voice);
			}
		}
	}
	player_voice_instances = active_voices;
}
